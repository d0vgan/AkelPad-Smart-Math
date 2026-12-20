#ifndef __HOSTSTACKCONSUME_BI__
#define __HOSTSTACKCONSUME_BI__

' Emulate a host that already used 600 kB of the native stack. Keep the
' process default stack size; occupy pages in 4 kB frames so each frame
' stays small, then run the test entry while those frames remain live.
const HOST_STACK_CONSUME_BYTES as Integer = 600 * 1024
const HOST_STACK_CONSUME_PAGE as Integer = 4096

declare sub Main()

private sub ConsumeHostStackThenMain(byval bytesToConsume as Integer)
  dim pad(0 to HOST_STACK_CONSUME_PAGE - 1) as UByte
  pad(0) = 1
  pad(HOST_STACK_CONSUME_PAGE - 1) = 1
  if bytesToConsume > HOST_STACK_CONSUME_PAGE then
    ConsumeHostStackThenMain(bytesToConsume - HOST_STACK_CONSUME_PAGE)
  else
    Main()
  end if
  pad(0) = 1
end sub

private sub RunMainAfterHostStackConsume()
  ConsumeHostStackThenMain(HOST_STACK_CONSUME_BYTES)
end sub

#endif
