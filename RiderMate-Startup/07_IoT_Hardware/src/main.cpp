#include <Arduino.h>
#include <BLEDevice.h>
#include <BLE2902.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_SSD1306.h>
#include "state.h"

constexpr int BUTTON=4,LED_PIN=5,BEEP=6;
Adafruit_MPU6050 imu;
Adafruit_SSD1306 oled(128,64,&Wire,-1);
Button button;
Request req;
BLECharacteristic *events;
QueueHandle_t receipts;
volatile bool connected=false,restart=false;
bool displayOK=false,imuOK=false;
float baseline=0;
const char *status="Hold 2s for test";
struct Reply {char data[11];};

class Link: public BLEServerCallbacks {
  void onConnect(BLEServer*) override {connected=true;}
  void onDisconnect(BLEServer*) override {connected=false; restart=true;}
};
class Receipt: public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic *c) override {
    auto data=c->getValue();
    if(data.size()!=10)return;
    Reply r={};
    memcpy(r.data,data.data(),10);
    xQueueSend(receipts,&r,0);
  }
};
float acceleration(){
  sensors_event_t a,g,t;
  if(!imu.getEvent(&a,&g,&t))return NAN;
  auto v=a.acceleration;
  return sqrtf(v.x*v.x+v.y*v.y+v.z*v.z);
}
bool calibrate(){
  float sum=0,minA=100,maxA=0;
  for(int i=0;i<100;i++){
    float a=acceleration();
    if(!isfinite(a)||a<8||a>12)return false;
    minA=fminf(a,minA); maxA=fmaxf(a,maxA); sum+=a;
    delay(10);
  }
  baseline=sum/100;
  return maxA-minA<0.6f;
}
void setup(){
  Serial.begin(115200);
  pinMode(BUTTON,INPUT_PULLUP);
  pinMode(LED_PIN,OUTPUT); pinMode(BEEP,OUTPUT);
  digitalWrite(BEEP,LOW);
  Wire.begin(8,9);
  displayOK=oled.begin(SSD1306_SWITCHCAPVCC,0x3c,true,false);
  imuOK=imu.begin() && calibrate();
  receipts=xQueueCreate(4,sizeof(Reply));
  if(!receipts){Serial.println("Queue failure"); while(true)delay(100);}
  BLEDevice::init("RM-Bench");
  auto server=BLEDevice::createServer();
  server->setCallbacks(new Link);
  auto service=server->createService("7cc10000-4a55-4db3-9600-0213b8573e20");
  events=service->createCharacteristic("7cc10001-4a55-4db3-9600-0213b8573e20",BLECharacteristic::PROPERTY_NOTIFY);
  events->addDescriptor(new BLE2902());
  auto ack=service->createCharacteristic("7cc10002-4a55-4db3-9600-0213b8573e20",BLECharacteristic::PROPERTY_WRITE);
  ack->setCallbacks(new Receipt);
  service->start();
  BLEDevice::getAdvertising()->addServiceUUID(service->getUUID());
  BLEDevice::startAdvertising();
}
void loop(){
  uint32_t now=millis();
  static uint32_t last=0;
  if(restart){restart=false; BLEDevice::startAdvertising();}
  if(req.expire(now))status="No phone receipt";
  if(req.pending && !connected){req.pending=false; status="Link lost";}
  Reply r;
  while(xQueueReceive(receipts,&r,0)==pdTRUE)
    if(req.accept(r.data))status="Phone receipt only";
  if(button.poll(!digitalRead(BUTTON),now)&&!req.pending){
    if(!connected)status="Offline. Retry";
    else{
      char token[9];
      snprintf(token,sizeof(token),"%08lx",(unsigned long)esp_random());
      req.begin(token,now);
      events->setValue("T:"+req.id);
      events->notify();
      status="Awaiting receipt";
    }
  }
  digitalWrite(LED_PIN,req.pending);
  digitalWrite(BEEP,req.pending && now-req.sent<100);
  if(now-last>=250){
    last=now;
    float delta=imuOK?acceleration()-baseline:NAN;
    if(!isfinite(delta))imuOK=false;
    Serial.printf("%s delta %.2f\n",status,delta);
    if(displayOK){
      oled.clearDisplay(); oled.setCursor(0,0); oled.setTextColor(SSD1306_WHITE);
      oled.println("TEST ONLY / NO SOS");
      oled.println(connected?"BLE connected":"BLE offline");
      oled.println(status);
      if(imuOK)oled.printf("Delta %.2f m/s2",delta);
      else oled.println("Check IMU / reboot");
      oled.display();
    }
  }
  delay(10);
}
