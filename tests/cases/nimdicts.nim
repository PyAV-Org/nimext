## `{k: v}` outside a `{.def.}` proc is Nim's array of pairs, and a dict
## where Python is given it: as a dict's or a list's item, an argument of
## Python's, an operand, and wherever a dict is expected.
import std/strutils

proc h1(): PyDict = return {"a": {"b": 1, "c": 2}}
proc h2(): PyDict = {"a": {"b": "x"}}
proc h3(): PyList = [{"a": 1}, {"b": 2}]
proc h4(x: PyObject): PyObject = (x, {"a": 1})
proc a1(o: PyObject) = o.append({"a": 1})
proc a2(d: PyObject): PyObject = d.get("zz", {"dflt": 1})
proc a3(d: PyDict): bool = d == {"a": 1}
proc a4(o: PyObject): PyObject = o(meta = {"a": 1})
proc local(c: bool): PyDict =
  let mix: PyDict = {"b": (1, {"z": 1}), "d": (if c: {"q": 1} else: {"q": 2})}
  mix
proc nimPairs(): int =
  let ps = {"x": 4, "y": 5}
  var total = 0
  for (k, v) in ps: total += v + k.len
  total
let listed = [(7, 1), (7, 2)]
proc keep(o: PyObject) = o.append(listed)

proc given*(o: PyList; f: PyObject): PyObject {.def.} =
  a1(o); keep(o)
  return (h1(), h2(), h3(), h4(2), a2({:}), a3({"a": 1}), a4(f), local(true), nimPairs())

proc r1(n: int): PyDict =
  case n
  of 0: {"a": 1}
  else: {"b": 2}
proc r2(s: string): PyDict =
  try: {"n": parseInt(s)} except ValueError: {"n": -1}
proc r3(): PyDict =
  block: {"n": 1}
proc r4(): PyDict = ({"n": 1})
proc r5(c: bool): PyDict = (if c: {"n": 1} else: {"n": 2})
proc r6(c: bool): PyDict =
  result = if c: {"n": 1} else: {"n": 2}
proc r8(c: bool): PyDict =
  let d: PyDict = if c: {"n": 1} else: {:}
  let x: PyDict = d or {"a": 1}
  x
proc r9(): PyDict =
  var d: PyDict
  d =
    {"a": 1}
  d["t"] = len(d)
  d
proc expected*(): PyObject {.def.} =
  return (r1(0), r1(1), r2("12"), r2("a"), r3(), r4(), r5(true), r6(false), r8(true), r8(false), r9())

type K* = ref object of RootObj
  n: int
  meta: PyDict
proc `=init`(self: K; n: int) =
  self.n = n
  let d = {"n": n, "s": "x"}
  self.meta = d
proc info*(self: K): PyObject {.property.} =
  let d = {"n": self.n, "t": "y"}
  d
proc both*(self: K): PyObject {.cpdef.} =
  let d = {"n": self.n}
  d

# A declaration's type says which: one that is an array's by another name,
# or an `openArray`, takes Nim's pairs.
type Pairs = array[2, (string, int)]
const fixedPairs: Pairs = {"a": 1, "b": 2}
proc pairTotal(xs: openArray[(string, int)] = {"x": 5, "y": 6}): int =
  for (k, v) in xs: result += v
proc pairPlain(): int =
  var q: Pairs
  q = {"c": 3, "d": 4}
  q[0][1]
proc byType*(): int {.def.} =
  let r: Pairs = {"e": 10, "f": 20}
  let d: PyDict = {"k": 1, "s": "x"}
  return fixedPairs[1][1] * 1000 + pairTotal() * 10 + pairPlain() + r[1][1] + len(d)
