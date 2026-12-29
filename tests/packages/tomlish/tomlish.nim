## A nimble package's module: plain Nim, which nimext leaves to Nim and
## compiles from its Nim (see tests/cases/nimpackage.nim). What it has is
## what the nimext dialect would read otherwise: a `ref object` that is
## no class, a `compileTime` proc that binds what the module declares
## before it, and overloads a seq chooses between.

import std/[macros, sequtils]

type Value* = ref object
  n*: int
  items*: seq[Value]

proc newArray*(): Value = Value(n: -1)
proc `?`*(n: int): Value = Value(n: n)

proc build(x: NimNode): NimNode {.compileTime.} =
  if x.kind == nnkBracket and x.len == 0: return newCall(bindSym"newArray")
  result = newCall(bindSym("?", brOpen), x)

macro `?*`*(x: untyped): untyped =
  ## `?*[]` is an empty array, and `?*n` the value of a number.
  build(x)

proc total*[T](elements: openArray[T]): int =
  for e in elements: result += e.n

proc total*(o: ref object): int = 1000

proc sum*(v: Value): int =
  ## Of an array, its items'; of another value, its own.
  if v.n == -1: total(v.items.mapIt(it)) else: v.n

proc arrayOf*(numbers: openArray[int]): Value =
  result = ?*[]
  for n in numbers: result.items.add ?*n
