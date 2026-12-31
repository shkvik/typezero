package main

import (
	"algorithms/shared"
	"fmt"
)

type place struct{ column, row int }

func readPlace() place {
	text := shared.ReadText()

	return place{int(text[0] - 'a'), int(text[1] - '1')}
}

func (p place) isNear(other place) bool {
	wide, high := shared.Abs(p.column-other.column), shared.Abs(p.row-other.row)

	return wide*high == 2 || wide+high == 0
}

func main() {
	rook, knight := readPlace(), readPlace()
	ways := 0

	for column := range 8 {
		for row := range 8 {
			own := place{column, row}
			isBeaten := column == rook.column || row == rook.row

			if !isBeaten && !own.isNear(rook) && !own.isNear(knight) {
				ways++
			}
		}
	}

	fmt.Println(ways)
}
