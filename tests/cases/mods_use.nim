## Another module's procs, called as C functions, and its classes: their
## fields and methods, and a subclass of one here.
from mods_base import Counter, twice, label, mustBePositive, reset, limit, registry, Sealed, history, Span, span, widened, corners, Seed, Loose, Deaf, Opted

type Stepper* = ref object of Counter
  step*: cint

proc `=init`(self: Stepper; step: cint) =
  self.n = 0
  self.step = step
  self.tag = nil

method bump*(self: Stepper; by: cint): cint =
  self.n += by * self.step
  self.n

method kind*(self: Stepper): PyStr {.cpdef.} = "stepper"

proc bumped*(c: Counter; by: cint): cint {.def.} = c.bump(by)

proc doubled*(x: cint): cint {.def.} = twice(x) + 1

proc labelled*(o: PyObject): PyStr {.def.} = label(o)

proc positive*(x: cint): cint {.def.} =
  mustBePositive(x)
  x

proc countOf*(c: Counter): cint {.def.} = c.n

proc tagged*(c: Counter; t: PyObject) {.def.} =
  c.tag = t

proc kindOf*(c: Counter): PyStr {.def.} = c.kind()

proc cleared*(c: Counter): cint {.def.} =
  c.reset()
  c.n

proc spanned*(): (int, PyStr, seq[int]) {.def.} =
  let s: Span = widened(span(1, 3), 2)
  (s.hi - s.lo, s.name, s.marks)

proc remember*(x: int): int {.def.} =
  ## another module's seq: its variable, shared
  history.add x
  history.len

proc limited*(x: cint): cint {.def.} =
  limit += 1
  min(x, limit)

proc registered*(k, v: PyObject): PyDict {.def.} =
  registry[k] = v
  registry

proc summed*(c: Counter; n: cint): cint {.def.} =
  for i in c.upTo(n): result += i

# `M.f(x)` through a module's name: the module's `f`, not `x`'s method
import mods_base as mb
proc labeled*(o: PyObject): PyStr {.def.} = mb.label(o)
proc retagged*(o: PyObject): PyTuple {.def.} =
  var x = o
  let n = mb.tagged(x, "a")
  discard mb.tagged(x, "bb")
  (n, x)

proc sealedHere*(n: int): Sealed {.def.} =
  ## (another module's `{.noPythonNew.}` class, made by `new`: its module
  ## exports its tp_new, which Python leaves out of the type)
  result = new(Sealed)
  result.n = n + 1

type SealedHere* = ref object of Sealed
  ## (a subclass of another module's `{.noPythonNew.}` class: its tp_new
  ## calls the base's, which that module exports)
  m* {.readonly.}: int

proc sealedSubHere*(): SealedHere {.def.} =
  result = new(SealedHere)
  result.m = 3

proc area*(w, h: int): int {.def.} = corners(w, h)[3] + corners(w, h)[1]

# `C(f: v)` of another module's class: made as `new(C)` makes it
proc counterMade*(n: cint; tag: PyObject): PyTuple {.def.} =
  let c = Counter(n: n, tag: tag)
  (c.n, c.tag)

# Another module's proc as a value: a function pointer of Nim's and of C's.
proc applyNim(f: proc (x: int): int {.nimcall.}; x: int): int = f(x)
proc applyC(f: proc (x: cint): cint {.cdecl.}; x: cint): cint = f(x)
proc handedOn*(x: int): int {.def.} =
  let h = mb.nextOf
  applyNim(mb.nextOf, x) * 10000 + h(x) * 100 + applyC(mb.nextC, cint(x))

# `C(args)` of a class, the run's: its `=cinit`s and `=init` as C calls
# them, another module's too, of the arguments as C has them
type Sprout* = ref object of Seed
  grown* {.public.}: cint

proc `=cinit`(self: Sprout; n: cint; tag: PyStr) =
  self.seen.append("sprout")

proc `=init`(self: Sprout; n: cint; tag: PyStr) =
  self.grown = n * 2
  self.seen.append("init")

proc seedOf*(n: cint): Seed {.def.} = Seed(n, "s")
proc sproutOf*(n: cint; tag: PyStr): Sprout {.def.} = Sprout(n, tag)
proc sproutAny*(n, tag: PyObject): Sprout {.def.} = Sprout(n, tag)
proc sproutLit*(): Sprout {.def.} = Sprout(7, "lit")
proc sproutWide*(n: int64): Sprout {.def.} = Sprout(n, "wide")

type Tight* = ref object of Loose
  w* {.public.}: cint
type Hard* = ref object of Deaf
  w* {.public.}: cint
proc `=cinit`(self: Tight; w: cint; name: PyStr) = self.w = w
proc `=cinit`(self: Hard; w: cint; name: PyStr) = self.w = w + self.heard
proc tightOf*(w: cint; name: PyStr): Tight {.def.} = Tight(w, name)
proc hardOf*(w: cint): Hard {.def.} = Hard(w, "h")

proc optedOf*(a: cint): PyTuple {.def.} =
  (Opted(a).got, Opted(a, 2).got, Opted(a, 2, false, "n").got, Opted(a, 2, false, "n", 5, 6).got)
# an `if` of a list, a tuple, a dict or bytes: by its size
proc sizeTruths*(l: PyList; t: PyTuple; d: PyDict; b: PyBytes; n: OrNone[PyDict]): PyList {.def.} =
  result = PyList()
  result.append(if l: 1 else: 0)
  result.append(if t: 1 else: 0)
  result.append(if d: 1 else: 0)
  result.append(if b: 1 else: 0)
  result.append(if n: 1 else: 0)

# ``C.`=new`(C, args)``: the object and its `=cinit`s as C calls them, and
# no `=init`
proc sproutNew*(n: cint; tag: PyStr): Sprout {.def.} = Sprout.`=new`(Sprout, n, tag)
proc hardNew*(w: cint): Hard {.def.} = Hard.`=new`(Hard, w, "h")
# `xs[i]` of a list or a tuple of a class, `i` a C integer: its own item
type Rack* = ref object of RootObj
  seeds* {.public.}: PyListOf[Seed]
proc `=cinit`(self: Rack) =
  self.seeds = []
proc put*(self: Rack; s: Seed) {.def.} = self.seeds.append(s)
proc at*(self: Rack; i: cint): Seed {.def.} = self.seeds[i]
proc last*(self: Rack): Seed {.def.} = self.seeds[^1]
proc tagAt*(self: Rack; i: uint32): PyStr {.def.} = self.seeds[i].tag
proc pick*(t: PyTuple; i: cint): PyObject {.def.} = t[i]
