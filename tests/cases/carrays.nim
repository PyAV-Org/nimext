# A C function's array parameter takes an array of any length or a pointer.
{.push header: "string.h", importc, nogil.}
proc memcmp(a, b: array[4, Const[uint8]]; n: csize_t): cint
{.pop.}
{.push header: "stdlib.h", importc, nogil.}
proc malloc(size: csize_t): pointer
proc free(p: pointer)
{.pop.}

proc same(p: ptr uint8): bool =
  var four: array[4, uint8]
  var eight: array[8, uint8]
  return memcmp(four, eight, 4) == 0 and memcmp(p, four, 4) == 0

proc room(n: cint): bool =
  ## `sizeof` is Nim's: an `int`, a constant where one is wanted, and of
  ## another integer type only by a conversion.
  const word = sizeof(int64)
  var block8: array[word, uint8]
  let p = malloc(csize_t(n * sizeof(int64)))
  let bytes = cint(9 * sizeof(int32))
  free(p)
  return bytes == 36 and block8.len == 8 and -1 < sizeof(int32)
