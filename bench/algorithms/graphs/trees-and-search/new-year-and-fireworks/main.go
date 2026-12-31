package main

import (
	"algorithms/shared"
	"fmt"
)

// part is where a part of the firework starts and its direction.
type part struct {
	x, y, direction int
}

func main() {
	steps := [8][2]int{{0, 1}, {1, 1}, {1, 0}, {1, -1}, {0, -1}, {-1, -1}, {-1, 0}, {-1, 1}}
	shared.ReadInt()
	visited := map[[2]int]bool{}
	parts := map[part]bool{{0, 0, 0}: true}

	for _, time := range shared.ReadInts() {
		next := map[part]bool{}

		for own := range parts {
			step := steps[own.direction]

			for cell := range time {
				visited[[2]int{own.x + cell*step[0], own.y + cell*step[1]}] = true
			}

			x, y := own.x+(time-1)*step[0], own.y+(time-1)*step[1]

			for _, turned := range []int{(own.direction + 1) % 8, (own.direction + 7) % 8} {
				next[part{x + steps[turned][0], y + steps[turned][1], turned}] = true
			}
		}

		parts = next
	}

	fmt.Println(len(visited))
}
