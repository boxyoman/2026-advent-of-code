package day8

import "core:fmt"

nextStr :: proc(oldStr: []u8, n: int) -> []u8{
  toAdd := oldStr[n-1:n-1+n]
  newStr := make([dynamic]u8, 0, len(oldStr) + len(toAdd))
  for c in oldStr {
    append(&newStr, c)
  }
  #reverse for c in toAdd {
    append(&newStr, c)
  }
  return newStr[:]
}

findR :: proc(oldStr: []u8, n: int, start: int, length: int) -> []u8 {
  str := nextStr(oldStr, n)

  if len(str) >= start + length {
    return str[start-1:start-1+length]
  }

  return findR(str, n+1, start, length)
}

find :: proc(seed: string, start: int, length: int) -> string{
  return transmute(string)findR(transmute([]u8)seed, 1, start, length)
}

main :: proc () {
  pass := find("abcde", 60, 8)
  // pass := find("bdmwrvhq", 1514, 16)
  fmt.println(pass)
}
