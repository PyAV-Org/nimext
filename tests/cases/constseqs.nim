## Seqs that Nim makes when compiling, held by a constant tuple, array or
## object (the module's own blocks, which no one owns: a variable has a
## copy), and `@` of an array of strings, seqs or objects.
import std/tables

const one = ("a", @[1, 2])
type Fn = object
  c, header: string
  check: bool
type Entry = tuple[name: string, fn: Fn]
func libc(header: string; names: varargs[string]): seq[Entry] =
  for name in names: result.add (name, Fn(c: name, header: header))
const stdio = libc("<stdio.h>", "read", "write")
const paths = @[("path", Fn(c: "os_path", header: "*", check: true))]
const mods = {"io": stdio, "os": paths, "both": stdio & paths, "none": @[]}
const rows = [@[1], @[2, 3], @[]]
const nested = @[@["a", "b"], @["c"]]

type Rule = object
  name: string
  args: seq[string]
  sizes: seq[int]

const rules = [Rule(name: "x", args: @["p", "q"], sizes: @[1, 2, 3]),
               Rule(name: "y", args: @[], sizes: @[4])]

proc oneSum*(): int {.def.} =
  var t = 0
  for x in one[1]: t += x
  t * 10 + one[0].len

proc pairCount*(key: string): int {.def.} =
  for (k, v) in mods:
    if k == key: return v.len
  -1

proc pairJoined*(): string {.def.} =
  var s = ""
  for (k, v) in mods:
    s.add k
    for (name, fn) in v: s.add ":" & name & "=" & fn.c & fn.header & $fn.check
    s.add ";"
  s

proc rowSum*(): int {.def.} =
  var t = 0
  for r in rows:
    for x in r: t += x
    t = t * 10 + r.len
  t

proc nestedText*(): string {.def.} =
  var s = ""
  for r in nested:
    for x in r: s.add x
    s.add "|"
  s

proc ruleText*(): string {.def.} =
  var s = ""
  for r in rules:
    s.add r.name
    for a in r.args: s.add a
    for z in r.sizes: s.add $z
    s.add ","
  s

proc grown*(): int {.def.} =
  # (a copy that a variable owns, which grows; the constant stays)
  var mine = one[1]
  mine.add 7
  var names = mods[0][1]
  names.add ("seek", Fn(c: "lseek"))
  names[0].fn.c.add "!"
  mine.len * 1000 + names.len * 100 + one[1].len * 10 + mods[0][1].len + mods[0][1][0].fn.c.len

var byModule: Table[string, Table[string, Fn]]
proc asTable*(module, name: string): string {.def.} =
  if byModule.len == 0:
    for (module, entries) in mods: byModule[module] = entries.toTable
  byModule.getOrDefault(module).getOrDefault(name, Fn(c: "?")).c

const cpus = ["amd64", "arm64", "i386"]
const sizes = [3, 5, 8]
const named = [("a", 1), ("bb", 2)]

type ArrLeaf = ref object
  n: int

proc fromConst*(k: int): string {.def.} =
  var xs = @cpus
  xs.add "riscv64"
  xs[0].add "!"
  let ys = if k > 0: @cpus else: @["one"]
  xs[0] & xs[^1] & $xs.len & ys[0] & $ys.len & cpus[0]

proc fromLocal*(k: int): string {.def.} =
  var arr: array[2, string] = ["x", "y"]
  arr[1].add $k
  var xs = @arr
  xs[0].add "?"
  arr[0].add "#"
  xs[0] & xs[1] & arr[0] & arr[1]

proc ofInts*(): int {.def.} =
  var xs = @sizes
  xs.add 1
  var t = 0
  for x in xs: t = t * 10 + x
  t

proc ofTuples*(): string {.def.} =
  var xs = @named
  xs.add ("c", 3)
  xs[0][0].add "!"
  var s = ""
  for (name, k) in xs: s.add name & $k
  s & named[0][0]

proc ofObjects*(k: int): int {.def.} =
  let arr: array[2, ArrLeaf] = [ArrLeaf(n: k), ArrLeaf(n: k + 1)]
  var xs = @arr
  xs.add ArrLeaf(n: 9)
  arr[0].n += 100
  xs[0].n * 100 + xs[1].n * 10 + xs.len

proc ofSeqs*(): int {.def.} =
  var arr: array[2, seq[int]] = [@[1, 2], @[3]]
  var xs = @arr
  xs[0].add 7
  arr[1].add 8
  xs[0].len * 1000 + xs[1].len * 100 + arr[0].len * 10 + arr[1].len

# A constant seq as a seq: a variable's copy of it, an argument, a result.
const words = @["one", "two", "three"]
const primes = @[2, 3, 5]
const ops: seq[Entry] = @[("add", Fn(c: "c_add")), ("neg", Fn(c: "c_neg"))]
var keptWords = words

proc widths(xs: seq[string]): int =
  for x in xs: result += x.len
proc theWords(): seq[string] = words

proc wholeSeqs*(): string {.def.} =
  var w = words
  w.add "four"
  var p = primes
  p.add 7
  var o = ops
  o[0].fn.c.add "!"
  o.add ops[1]
  keptWords[0] = w[^1]
  var back = theWords()
  back[0] = "ONE"
  $w.len & $p.len & $primes.len & $widths(words) & o[0].fn.c & ops[0].fn.c & $o.len &
    keptWords[0] & $keptWords.len & back[0] & words[0] & $(words & w).len &
    $(words == theWords()) & $(5 in primes) & $primes

# `{k: v}` declared an array is Nim's array of pairs, no dict of Python's.
const sized: array[2, (string, seq[int])] = {"a": @[1, 2], "b": @[3]}

proc typedPairs*(k: int): string {.def.} =
  let local: array[2, (string, int)] = {"x": k, "y": k + 1}
  var mine: array[2, (string, seq[int])] = {"p": @[k], "q": @[]}
  mine[1][1].add k
  var s = ""
  for (name, xs) in sized: s.add name & $xs.len
  for (name, n) in local: s.add name & $n
  for (name, xs) in mine: s.add name & $xs.len
  s
