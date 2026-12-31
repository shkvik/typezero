package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	order, rest := shared.ReadPair()
	x, y := 0, 0

	for side := 1; side < 1<<order; side *= 2 {
		right := rest / 2 % 2
		up := (rest ^ right) & 1

		if up == 0 {
			if right == 1 {
				x, y = side-1-x, side-1-y
			}

			x, y = y, x
		}

		x += side * right
		y += side * up
		rest /= 4
	}

	fmt.Println(x, y)
}
