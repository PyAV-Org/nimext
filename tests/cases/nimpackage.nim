## A nimble package's module, found by a search path that holds the
## package's `.nimble` file: plain Nim, left to Nim as its library is.

import tomlish

proc sums*(numbers: seq[int]): seq[int] {.def.} =
  let a = arrayOf(numbers)
  result.add sum(a)
  result.add sum(?7)
  result.add a.items.len
  result.add newArray().n
