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

part1 :: proc () {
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


part2 :: proc () {
  count := 0
  for row,rowi in field {
    for coli :u32 = 0; coli < FieldMaxX; coli += 1 {
      if coli in row {
        for rowj := rowi; rowj < cast(int)FieldMaxY; rowj += 1 { // you could do smaller than FieldMaxY, but I'm not sure what that is
          for colj :u32 = coli+1; colj < FieldMaxX; colj += 1 { // you could do smaller than FieldMaxX, but I'm not sure what that is
            if colj in field[rowj] {
              xdiff := cast(int)(colj - coli)
              ydiff := rowj - rowi
              x1 := cast(int)coli - ydiff
              y1 := rowi + xdiff
              if x1 < 0 || y1 < 0  || y1 >= cast(int)FieldMaxY{
                continue
              }
              x2 := cast(int)colj - ydiff
              y2 := cast(int)rowj + xdiff
              if x2 < 0 || y2 < 0 || y2 >= cast(int)FieldMaxY {
                continue
              }
              if cast(u32)x1 in field[y1] && cast(u32)x2 in field[y2] {
                count += 1
              }
            }
          }
        }
      }
    }
  }
  fmt.println(count)
}

main :: proc () {
  fillField()
  part2()
}
