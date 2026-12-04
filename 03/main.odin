package day3

import "core:fmt"

FieldMaxX : u32 : 145
FieldMaxY : u32 : 145

FieldSet :: bit_set[0..=FieldMaxX; [3]u64]


field : [FieldMaxY]FieldSet

data := #load("input")

fillField :: proc() {
  currentRow := 0
  indexInRow : u32 = 0
  for d,i in data {
    switch d {
      case '.':
        indexInRow += 1
        continue
      case '#':
        a : FieldSet = {indexInRow}
        field[currentRow] |= a
        indexInRow += 1
      case '\n':
        currentRow += 1
        indexInRow = 0
      case:
    }
  }
}

main :: proc () {
  fillField()
  count := 0
  for row,rowi in field {
    for i :u32 = 0; i < FieldMaxX; i += 1 {
      if i in row {
        for j :u32 = i+1; j < FieldMaxX; j += 1 {
          if j in row {
            testing : FieldSet = {i, j}
            row2i := cast(u32)rowi + (j - i)
            if row2i >= FieldMaxY {
              break
            }
            row2 := field[row2i]
            if testing & row2 == testing {
              count += 1
            }
          }
        }
      }
    }
  }
  fmt.println(count)
}
