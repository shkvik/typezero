package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	size := shared.ReadInt()
	factorials := shared.NewFactorials(size, modulo)
	lines, crossed, row := 0, 0, 1

	for left := range size {
		taken := size - left
		sign := factorials.Choose(size, taken)

		if taken%2 == 0 {
			sign = modulo - sign
		}

		free := shared.Power(row, size, modulo)
		own := free * shared.Power(3, taken, modulo) % modulo
		mixed := (shared.Power(row-1, size, modulo) - free + modulo) % modulo
		lines = (lines + sign*own) % modulo
		crossed = (crossed + sign*mixed) % modulo
		row = row * 3 % modulo
	}

	fmt.Println((2*lines + 3*crossed) % modulo)
}
