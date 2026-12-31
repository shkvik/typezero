package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type point struct{ x, y int }

func main() {
	x, y := shared.ReadPair()
	place := point{}
	path := []point{place}

	for _, command := range shared.ReadText() {
		switch command {
		case 'U':
			place.y++
		case 'D':
			place.y--
		case 'L':
			place.x--
		case 'R':
			place.x++
		}

		path = append(path, place)
	}

	isReached := func(from point) bool {
		dx, dy, times := x-from.x, y-from.y, 0

		if place.x != 0 {
			times = dx / place.x
		} else if place.y != 0 {
			times = dy / place.y
		}

		return times >= 0 && times*place.x == dx && times*place.y == dy
	}
	if slices.ContainsFunc(path, isReached) {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
