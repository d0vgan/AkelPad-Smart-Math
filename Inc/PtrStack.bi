#ifndef __PTRSTACK_BI__
#define __PTRSTACK_BI__

'' Heap stack of opaque pointers (LIFO). Mirror PtrArray conventions: chunked growth,
'' optional deleter on Clear/destructor, non-copyable. Parser stores NestFrame ptrs here.

const PTR_STACK_CHUNK as Integer = 16

type PtrStackDeleterType as sub(byval as Any Ptr)

type PtrStack
public:
  declare constructor()
  declare constructor(byval customDeleter as PtrStackDeleterType)
  declare destructor()
  declare sub Clear()
  declare sub Push(byval p as Any Ptr)
  declare function Pop() as Any Ptr
  declare function Top() as Any Ptr
  declare function Depth() as Integer
  declare function Capacity() as Integer
  declare function At(byval index as Integer) as Any Ptr

private:
  declare constructor(byref rhs as PtrStack)
  declare operator let(byref rhs as PtrStack)

  m_items(any) as Any Ptr
  m_depth as Integer
  m_capacity as Integer
  m_deleter as PtrStackDeleterType
end type

constructor PtrStack()
  m_depth = 0
  m_capacity = PTR_STACK_CHUNK
  m_deleter = 0
  redim m_items(0 to m_capacity - 1)
end constructor

constructor PtrStack(byval customDeleter as PtrStackDeleterType)
  m_depth = 0
  m_capacity = PTR_STACK_CHUNK
  m_deleter = customDeleter
  redim m_items(0 to m_capacity - 1)
end constructor

destructor PtrStack()
  Clear()
  erase m_items
  m_capacity = 0
end destructor

sub PtrStack.Clear()
  if m_deleter <> 0 then
    dim i as Integer
    for i = 0 to m_depth - 1
      m_deleter(m_items(i))
      m_items(i) = 0
    next
  end if
  m_depth = 0
end sub

sub PtrStack.Push(byval p as Any Ptr)
  if m_capacity = 0 then
    m_capacity = PTR_STACK_CHUNK
    redim m_items(0 to m_capacity - 1)
  elseif m_depth >= m_capacity then
    m_capacity += PTR_STACK_CHUNK
    redim preserve m_items(0 to m_capacity - 1)
  end if
  m_items(m_depth) = p
  m_depth += 1
end sub

function PtrStack.Pop() as Any Ptr
  if m_depth <= 0 then return 0
  m_depth -= 1
  dim p as Any Ptr = m_items(m_depth)
  m_items(m_depth) = 0
  return p
end function

function PtrStack.Top() as Any Ptr
  if m_depth <= 0 then return 0
  return m_items(m_depth - 1)
end function

function PtrStack.Depth() as Integer
  return m_depth
end function

function PtrStack.Capacity() as Integer
  return m_capacity
end function

function PtrStack.At(byval index as Integer) as Any Ptr
  if index < 0 orelse index >= m_depth then return 0
  return m_items(index)
end function

#endif
