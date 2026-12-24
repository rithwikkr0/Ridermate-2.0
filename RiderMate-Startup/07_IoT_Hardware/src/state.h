#pragma once
#include <stdint.h>
#include <string>
struct Button {
  bool down=false, fired=false;
  uint32_t start=0;
  bool poll(bool pressed,uint32_t now) {
    if (!pressed) {down=fired=false; return false;}
    if (!down) {start=now; down=true;}
    if (!fired && now-start>=2000) {fired=true; return true;}
    return false;
  }
};
struct Request {
  std::string id;
  uint32_t sent=0;
  bool pending=false;
  void begin(std::string token,uint32_t now){id=token; sent=now; pending=true;}
  bool expire(uint32_t now){
    if(pending && now-sent>=15000){pending=false; return true;}
    return false;
  }
  bool accept(std::string msg){
    if(!pending || msg!="A:"+id)return false;
    pending=false; return true;
  }
};
