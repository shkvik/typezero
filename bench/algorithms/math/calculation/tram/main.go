package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	end, from, to := shared.ReadTriple()
	tramPace, ownPace := shared.ReadPair()
	place, step := shared.ReadPair()
	wanted := 1

	if to < from {
		wanted = -1
	}

	meters := 0

	for place != from || step != wanted {
		if place+step < 0 || place+step > end {
			step = -step

			if place == from && step == wanted {
				break
			}
		}

		place += step
		meters++
	}

	distance := shared.Abs(from - to)
	fmt.Println(min(distance*ownPace, (meters+distance)*tramPace))
}
