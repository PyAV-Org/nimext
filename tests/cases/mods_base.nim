## A module whose procs and classes another one uses: its C functions,
## and its classes, which that one subclasses.
type Counter* = ref object of RootObj
  n*: cint
  tag*: PyObject

proc `=init`(self: Counter; n: cint = 0) =
  self.n = n
  self.tag = nil

method bump*(self: Counter; by: cint): cint {.base.} =
  self.n += by
  self.n

method kind*(self: Counter): PyStr {.cpdef, base.} = "counter"

method reset*(self: Counter) {.base.} =
  self.n = 0

proc twice*(x: cint): cint = x * 2

proc label*(o: PyObject): PyStr = &"<{o}>"

proc mustBePositive*(x: cint) =
  if x <= 0:
    raise ValueError("not positive: " & $x)

proc nameOf*(c: Counter): PyStr {.def.} = c.kind()

var limit*: cint = 7
var registry*: PyDict = {:}
var history*: seq[int] = @[1]

proc historyOf*(): seq[int] {.def.} = history

type Span* = object
  ## an object that another module's procs take and give: one C struct,
  ## named by this module, in both
  lo*, hi*: int
  name*: PyStr
  marks*: seq[int]

proc span*(lo, hi: int): Span = Span(lo: lo, hi: hi, name: "span", marks: @[lo])

proc widened*(s: Span; by: int): Span =
  result = s
  result.lo -= by
  result.hi += by
  result.marks.add by

iterator upTo*(self: Counter; n: cint): cint {.def.} =
  for i in 0 ..< n: yield i

proc tagged*(o: var PyObject; tag: PyStr): int =
  ## (a `var` parameter of a Python type: called as `mb.tagged(x, "t")` too)
  o = tag & ":" & $o
  len(tag)

# a class Python cannot make (`{.noPythonNew.}`), nor its subclass: this
# module makes them, and another module, by `new(C)`
type Sealed* {.noPythonNew.} = ref object of RootObj
  n* {.readonly.}: int

type SealedSub* = ref object of Sealed

proc sealed*(n: int): Sealed {.def.} =
  result = new(Sealed)
  result.n = n

proc sealedSub*(): SealedSub {.def.} =
  result = new(SealedSub)
  result.n = 2

proc sealedCalled*(): Sealed {.def.} = Sealed()

# A proc whose result is an array, which another module calls: C returns
# it in a struct, one of the same name in each
proc corners*(w, h: int): array[4, int] =
  [0, w, h, w * h]

# (procs that another module hands on as values)
proc nextOf*(x: int): int = x + 1
proc nextC*(x: cint): cint {.cdecl.} = x + 2

# A class with a `=cinit`, which another module's `Seed(n, tag)` calls as
# C calls it, and whose subclass there has its own.
type Seed* = ref object of RootObj
  n* {.public.}: cint
  tag* {.public.}: PyStr
  seen* {.public.}: PyList

proc `=cinit`(self: Seed; n: cint; tag: PyStr) =
  if n < 0: raise newException(ValueError, "a seed below zero")
  self.n = n
  self.tag = tag
  self.seen = PyList()
  self.seen.append("seed")

# One whose `=cinit` takes whatever is given, as a base that leaves the
# arguments to its subclasses does; one reads them, one does not.
type Loose* = ref object of RootObj
  got* {.public.}: PyObject
type Deaf* = ref object of RootObj
  heard* {.public.}: cint

proc `=cinit`(self: Loose; args: varargs[PyObject]; kwargs: PyKwargs) =
  self.got = (args, kwargs)
proc `=cinit`(self: Deaf; args: varargs[PyObject]; kwargs: PyKwargs) =
  self.heard = 1

# One whose `=cinit` has defaults, which a call that leaves them out has
type Opted* = ref object of RootObj
  got* {.public.}: PyObject

proc `=cinit`(self: Opted; a: cint; b: cint = 7; flag: bool = true; name: PyObject = "dflt";
              extra: PyObject = nil; big: PyObject = 3) =
  self.got = (a, b, flag, name, extra, big)

