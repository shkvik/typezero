package main

import (
	"algorithms/shared"
	"fmt"
)

type watch struct {
	hours, minutes, hourPlaces, minutePlaces int
}

func places(most int) int {
	if most < 7 {
		return 1
	}

	return 1 + places(most/7)
}

func (w watch) count(place, used, hour, minute int) int {
	if place == w.hourPlaces+w.minutePlaces {
		if hour < w.hours && minute < w.minutes {
			return 1
		}

		return 0
	}

	total := 0

	for digit := range 7 {
		if used>>digit&1 == 1 {
			continue
		}
		if place < w.hourPlaces {
			total += w.count(place+1, used|1<<digit, hour*7+digit, minute)
		} else {
			total += w.count(place+1, used|1<<digit, hour, minute*7+digit)
		}
	}

	return total
}

func main() {
	hours, minutes := shared.ReadPair()
	own := watch{hours, minutes, places(hours - 1), places(minutes - 1)}

	if own.hourPlaces+own.minutePlaces > 7 {
		fmt.Println(0)

		return
	}

	fmt.Println(own.count(0, 0, 0, 0))
}
