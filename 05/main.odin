package day5

import "core:fmt"
import "core:mem"
import "core:slice"
import "base:runtime"


Num :: struct {
  num : i32
}

Mult :: struct {
  m : i32
}

Div :: struct {
  div : i32
}

Replace :: struct {
  o : i32,
  r : i32,
}

Oct :: struct {}

Bksp :: struct {}


Op :: union {
  Num, Mult, Div, Replace, Oct, Bksp
}


parse :: proc([]u8) -> []Op {
  ops := make([dynamic]Op, 0, 30)

  return ops[:]
}

toNum :: proc (str: []u8) -> i32 {
  result :i32 = 0
  for c in str {
    if c >= 0x30 && c <= 0x39 {
      result = result * 10 + (cast(i32)c - 0x30)
    }
  }
  return result
}

operate :: proc (cur:i32, op:Op) -> (next: i32) {
  next = 0
  switch o in op {
  case Num:
    next = cur * 10 + o.num
  case Mult:
    next = cur * o.m
  case Div:
    next = cur / o.div
  case Replace:
    if cur == 0 && o.o == 0 {
      return o.r
    }
    buf : [dynamic; 30]u8
    current := cur
    for current > 0 {
      append(&buf, cast(u8)(current % 10))
      current /= 10
    }
    result : i32 = 0
    #reverse for n in buf {
      if cast(i32)n == o.o {
        result = result * 10 + o.r
      } else {
        result = result * 10 + cast(i32)n
      }
    }
    next = result
  case Oct:
    arena : mem.Arena
    buff : [30]u8 // probably bigger than I need
    mem.arena_init(&arena, buff[:])
    alloc := mem.arena_allocator(&arena)
    oct := fmt.aprintf("%o", cur, allocator = alloc)
    next = toNum(transmute([]u8)oct)
  case Bksp:
    next = cur / 10
  }
  return
}

operate2 :: proc (cur:i32, op:Op) -> (next: i32) {
  next = operate(cur, op)
  if !(next < 10000) {
    next = cur
  }
  return
}

example : []Op = {
  Num { num = 9},
  Mult { m = 9},
  Div { div = 2 },
  Replace { o = 1, r = 9 },
  Oct{},
  Bksp{},
}

input : []Op = {
  Div { div = 2},
  Replace { o = 0, r = 1 },
  Replace { o = 1, r = 9 },
  Bksp{},
  Mult { m = 5},
  Num { num = 2},
  Num { num = 9},
  Mult { m = 8},
  Oct{},
}

part1 :: proc() {
  ops := input

  nums : [dynamic; 1000]i32
  for op1 in ops {
    result1 := operate(0, op1)
    if !slice.contains(nums[:], result1) {
      append(&nums, result1)
    }
    for op2 in ops {
      result2 := operate(operate(0, op1), op2)
      if !slice.contains(nums[:], result2) {
        append(&nums, result2)
      }
      for op3 in ops {
        result3 := operate(operate(operate(0, op1), op2), op3)
        if !slice.contains(nums[:], result3) {
          append(&nums, result3)
        }
      }
    }
  }

  slice.sort(nums[:])

  sum :i32 = 0
  for num in nums {
    sum += num
  }
  fmt.println(sum)
}


nextIter :: proc (
  ops: []Op,
  cur: i32,
  nums: ^[dynamic; 10000]i32,
) {
  for op in ops {
    result := operate2(cur, op)
    if slice.contains(nums[:], result) {
      continue
    } else {
      slice.sort((nums^)[:])
      r := append(nums, result)
      if r == 0 {
        fmt.println("append failed")
      }
      if result == cur {
        continue
      }
      nextIter(ops, result, nums)
    }
  }
}

part2 :: proc() {
  nums : [dynamic; 10000]i32
  append(&nums, 0)
  nextIter(input, 0, &nums)
  sum :i32= 0
  for n in nums {
    sum += n
  }
  fmt.println(sum)
}

main :: proc() {
  part2()
}
