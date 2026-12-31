package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	moves := shared.ReadInt()
	low, high := 0, 1_000_000_000

	for low < high {
		ring := (low + high + 1) / 2

		if 3*ring*(ring+1) <= moves {
			low = ring
		} else {
			high = ring - 1
		}
	}

	ring := low + 1
	left := moves - 3*low*(low+1)
	x, y := 2*low, 0
	legs := [][3]int{
		{1, 2, 1},
		{-1, 2, ring - 1},
		{-2, 0, ring},
		{-1, -2, ring},
		{1, -2, ring},
		{2, 0, ring},
		{1, 2, ring},
	}

	for _, leg := range legs {
		taken := min(leg[2], left)
		x += leg[0] * taken
		y += leg[1] * taken
		left -= taken
	}

	fmt.Println(x, y)
}
