package main

import (
	"algorithms/shared"
	"fmt"
)

func refuels(end, tank, station, journeys int) int {
	left, count := tank-station, 0

	if left < 0 {
		return -1
	}

	for journey := 1; journey <= journeys; journey++ {
		needed := station

		if journey%2 == 1 {
			needed = end - station
		}
		if journey < journeys {
			needed *= 2
		}
		if left < needed {
			left = tank
			count++
		}
		if left < needed {
			return -1
		}

		left -= needed
	}

	return count
}

func main() {
	numbers := shared.ReadInts()
	fmt.Println(refuels(numbers[0], numbers[1], numbers[2], numbers[3]))
}
