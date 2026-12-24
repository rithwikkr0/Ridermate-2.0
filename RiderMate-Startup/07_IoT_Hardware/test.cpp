#include "src/state.h"
#include <cassert>
int main(){
  Button b;
  assert(!b.poll(true,0)); assert(!b.poll(false,40));
  assert(!b.poll(true,50)); assert(!b.poll(true,2049));
  assert(b.poll(true,2050)); assert(!b.poll(true,6000));
  Request r;
  r.begin("abc",0); assert(!r.accept("A:abd"));
  assert(r.accept("A:abc")); assert(!r.accept("A:abc"));
  r.begin("def",UINT32_MAX-100); assert(!r.expire(14898));
  assert(r.expire(14899)); assert(!r.accept("A:def"));
}
