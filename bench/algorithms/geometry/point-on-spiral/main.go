package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	goalX, goalY := shared.ReadPair()
	x, y := 0, 0
	steps := [][2]int{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}

	if goalX == 0 && goalY == 0 {
		fmt.Println(0)

		return
	}

	for turns := 0; ; turns++ {
		for range turns/2 + 1 {
			x, y = x+steps[turns%4][0], y+steps[turns%4][1]

			if x == goalX && y == goalY {
				fmt.Println(turns)

				return
			}
		}
	}
}
