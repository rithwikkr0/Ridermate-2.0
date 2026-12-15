#include <Arduino.h>
#include <NimBLEDevice.h>
#include <algorithm>
#include <array>
#include <atomic>

constexpr int kButtonPin = 3;
constexpr int kLedPin = 4;
constexpr char kService[] = "90f1a000-4ec0-44eb-8a9a-48d369b8aa00";
constexpr char kEvent[] = "90f1a001-4ec0-44eb-8a9a-48d369b8aa00";
constexpr char kControl[] = "90f1a002-4ec0-44eb-8a9a-48d369b8aa00";

struct Control {
  uint8_t kind;
  std::array<uint8_t, 8> id;
};

QueueHandle_t controls;
NimBLECharacteristic* events;
std::atomic<uint16_t> peer{BLE_HS_CONN_HANDLE_NONE};
std::atomic<bool> subscribed{false};
std::array<uint8_t, 9> pending{};
uint32_t bootNonce;
uint32_t sequence = 0;
uint32_t created = 0;
uint32_t lastSent = 0;
uint32_t acknowledged = 0;
uint32_t changedAt = 0;
bool rawPressed = false;
bool stablePressed = false;

class ServerCallbacks : public NimBLEServerCallbacks {
  void onConnect(NimBLEServer* server, NimBLEConnInfo& connection) override {
    if (peer != BLE_HS_CONN_HANDLE_NONE) {
      server->disconnect(connection.getConnHandle());
      return;
    }
    peer = connection.getConnHandle();
  }

  void onDisconnect(NimBLEServer*, NimBLEConnInfo& connection, int) override {
    if (peer == connection.getConnHandle()) {
      subscribed = false;
      peer = BLE_HS_CONN_HANDLE_NONE;
    }
  }
};

class EventCallbacks : public NimBLECharacteristicCallbacks {
  void onSubscribe(NimBLECharacteristic*, NimBLEConnInfo& info, uint16_t value) override {
    if (info.getConnHandle() == peer) {
      subscribed = info.isEncrypted() && (value & 1);
    }
  }
};

class ControlCallbacks : public NimBLECharacteristicCallbacks {
  void onWrite(NimBLECharacteristic* characteristic, NimBLEConnInfo& info) override {
    if (!info.isEncrypted() || info.getConnHandle() != peer) return;
    const auto value = characteristic->getValue();
    Control request{};
    if (value.size() == 1 && value.data()[0] == 'T') {
      request.kind = 'T';
    } else if (value.size() == 9 && value.data()[0] == 'A') {
      request.kind = 'A';
      std::copy_n(value.data() + 1, 8, request.id.begin());
    } else {
      return;
    }
    xQueueSend(controls, &request, 0);
  }
};

void queueEvent(uint8_t kind, uint32_t now) {
  if (!subscribed || pending[0] != 0) return;
  ++sequence;
  pending[0] = kind;
  for (int i = 0; i < 4; i++) {
    pending[1 + i] = bootNonce >> (8 * i);
    pending[5 + i] = sequence >> (8 * i);
  }
  created = now;
  lastSent = now - 400;
}

void setup() {
  pinMode(kButtonPin, INPUT_PULLUP);
  pinMode(kLedPin, OUTPUT);
  bootNonce = esp_random();
  controls = xQueueCreate(8, sizeof(Control));
  if (!controls) return;

  NimBLEDevice::init("RiderMate Button");
  NimBLEDevice::setSecurityAuth(true, false, true);
  NimBLEDevice::setSecurityIOCap(BLE_HS_IO_NO_INPUT_OUTPUT);
  auto* server = NimBLEDevice::createServer();
  static ServerCallbacks serverCallbacks;
  server->setCallbacks(&serverCallbacks, false);
  server->advertiseOnDisconnect(true);
  auto* service = server->createService(kService);
  events = service->createCharacteristic(kEvent, NIMBLE_PROPERTY::NOTIFY);
  auto* control = service->createCharacteristic(
      kControl, NIMBLE_PROPERTY::WRITE | NIMBLE_PROPERTY::WRITE_ENC);
  static EventCallbacks eventCallbacks;
  static ControlCallbacks controlCallbacks;
  events->setCallbacks(&eventCallbacks);
  control->setCallbacks(&controlCallbacks);
  service->start();
  auto* advertising = NimBLEDevice::getAdvertising();
  NimBLEAdvertisementData scanResponse;
  scanResponse.setName("RiderMate Button");
  advertising->setScanResponseData(scanResponse);
  advertising->addServiceUUID(kService);
  advertising->enableScanResponse(true);
  advertising->start();
}

void loop() {
  if (!controls) { delay(100); return; }
  const uint32_t now = millis();
  const bool pressed = digitalRead(kButtonPin) == LOW;
  if (pressed != rawPressed) {
    rawPressed = pressed;
    changedAt = now;
  }
  if (stablePressed != rawPressed && now - changedAt >= 35) {
    stablePressed = rawPressed;
    if (stablePressed) queueEvent('S', now);
  }

  Control request{};
  while (xQueueReceive(controls, &request, 0) == pdTRUE) {
    if (request.kind == 'T') {
      queueEvent('T', now);
    } else if (pending[0] && std::equal(request.id.begin(), request.id.end(), pending.begin() + 1)) {
      pending[0] = 0;
      acknowledged = now;
    }
  }

  if (!subscribed || now - created > 4000) pending[0] = 0;
  if (pending[0] && now - lastSent >= 400) {
    events->notify(pending.data(), pending.size(), peer);
    lastSent = now;
  }
  const bool ackPulse = acknowledged != 0 && now - acknowledged < 600;
  digitalWrite(kLedPin, subscribed ? (ackPulse || (pending[0] && now % 200 < 100))
                                  : (now % 1000 < 100));
  delay(10);
}
