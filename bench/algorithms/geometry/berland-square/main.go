package main

import (
	"algorithms/shared"
	"fmt"
)

// meet gives the points where the circles of one center meet the others, and the circles that meet none.
func meet(distance, count, others int) (int, int) {
	points, alone := 0, 0

	for radius := 1; radius <= count; radius++ {
		nearest, farthest := shared.Abs(distance-radius), distance+radius
		from, to := max(1, nearest), min(others, farthest)

		if from > to {
			alone++
			continue
		}

		points += 2 * (to - from + 1)

		if from == nearest {
			points--
		}
		if to == farthest {
			points--
		}
	}

	return points, alone
}

func main() {
	numbers := shared.ReadInts()
	first, second := numbers[0], numbers[2]
	distance := shared.Abs(numbers[1] - numbers[3])
	points, alone := meet(distance, first, second)
	_, others := meet(distance, second, first)
	regions := points + alone + others + 1

	if alone < first {
		regions++
	}

	fmt.Println(regions)
}
