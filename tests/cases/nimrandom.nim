## `std/random`, compiled from its Nim: a seeded generator gives what
## native Nim gives (see nimrandom_check.py).

import std/[random]

proc seeded*(seed: int): seq[string] {.def.} =
  ## The default generator, seeded.
  randomize(seed)
  result.add $rand(100) & " " & $rand(-5 .. 5) & " " & $rand(1'i32 .. 6'i32) & " " & $rand(0'i64 .. 1_000_000_000_000'i64)
  result.add $rand(1.0) & " " & $rand(-2.5 .. 2.5) & " " & $rand(bool) & " " & $rand(uint8) & " " & $rand('a' .. 'z')
  var a = @[1, 2, 3, 4, 5, 6, 7, 8]
  shuffle(a)
  result.add $a & " " & $sample(a) & " " & $sample([10, 20, 30]) & " " & $sample({1'u8, 5, 9})
  result.add $sample(["a", "b", "c"], [1, 2, 7]) & " " & $gauss(0.0, 1.0)

proc own*(seed: int64): seq[string] {.def.} =
  ## A generator of its own, which leaves the default one alone.
  var r = initRand(seed)
  result.add $r.rand(100) & " " & $r.rand(-5 .. 5) & " " & $r.rand(1.0) & " " & $r.next()
  var a = @["x", "y", "z", "w"]
  r.shuffle(a)
  result.add $a & " " & r.sample(a) & " " & $r.rand(int8) & " " & $r.gauss(10.0, 2.0)
  r.skipRandomNumbers()
  result.add $r.next() & " " & $r.rand(1'u64 .. 9'u64)

proc unseeded*(n: int): seq[int] {.def.} =
  ## `randomize()` seeds from the system: the numbers are in range, and
  ## two runs differ.
  randomize()
  for i in 0 ..< n: result.add rand(1_000_000_000)
