package day6

import "core:fmt"
import "core:strconv"
import "core:unicode/utf8"

data := #load("input")

PointData :: [dynamic]u16

GridSize :: 41

insertConnection :: proc (field: ^map[u16]PointData, id1, id2:u16) {
  if id1 in field {
    append(&field[id1], id2)
  } else {
    arr := make([dynamic]u16, 0, 4)
    append(&arr, id2)
    field[id1] = arr
  }
  if id2 in field {
    append(&field[id2], id1)
  } else {
    arr := make([dynamic]u16, 0, 4)
    append(&arr, id1)
    field[id2] = arr
  }
}

loadData :: proc (field: ^map[u16]PointData) {
  curNum: [dynamic;4]rune
  curId :u16 = 0
  for d in transmute(string)data {
    switch d {
    case '\n', ',':
      num, ok := strconv.parse_uint(utf8.runes_to_string(curNum[:]))
      assert(ok)
      clear(&curNum)
      insertConnection(field, curId, cast(u16)num)
    case '0' ..= '9':
      append(&curNum, d)
    case '-':
      num, ok := strconv.parse_uint(utf8.runes_to_string(curNum[:]))
      assert(ok)
      clear(&curNum)
      curId = cast(u16)num
    }
  }
}

Corner :: struct {
  id: u16,
  connections: PointData,
}

removeElem :: proc (arr: ^PointData, elem: u16) {
  idx := 0
  for a,i in arr {
    if a == elem {
      idx = i
      break
    }
  }
  unordered_remove(arr, idx)
}


main :: proc () {
  field := make(map[u16]PointData, GridSize*GridSize)
  loadData(&field)
  fmt.println(field)

  corner: u16
  for key, connections in field {
    if len(connections) == 2 {
      corner = key
    }
  }

  grid: [GridSize][GridSize]u16
  grid[0][0] = corner

  for i := 1; i < GridSize * GridSize; i += 1 {
    x := i % GridSize
    y := i / GridSize
    if x != 0 {
      if y == 0 {
        prevId := grid[y][x-1]
        curId :u16 = 0
        for conId in field[prevId] {
          if(len(field[conId]) < 4) {
            curId = conId
          }
        }
        grid[y][x] = curId
        removeElem(&field[curId], prevId)
        removeElem(&field[prevId], curId)
      } else {
        prevIdx := grid[y][x-1]
        prevIdy := grid[y-1][x]
        curId : u16 = 0
        for conId1 in field[prevIdx] {
          for conId2 in field[prevIdy] {
            if conId1 == conId2 {
              curId = conId1
              break
            }
          }
        }
        assert(curId != 0)
        grid[y][x] = curId
        removeElem(&field[curId], prevIdx)
        removeElem(&field[curId], prevIdy)
        removeElem(&field[prevIdx], curId)
        removeElem(&field[prevIdy], curId)
      }
    } else {
      prevId := grid[y-1][x]
      curId := field[prevId][0]
      grid[y][x] = curId
      removeElem(&field[curId], prevId)
      removeElem(&field[prevId], curId)
    }
  }
  fmt.println(grid)

  fmt.println(grid[GridSize/2][GridSize/2])
}
