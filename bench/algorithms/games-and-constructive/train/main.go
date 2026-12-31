package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1_000_000

func main() {
	wagons, start, controller := shared.ReadTriple()
	step := 1

	if shared.ReadText() == "to head" {
		step = -1
	}

	states := shared.ReadText()
	places := []int{controller}

	for minute := range states {
		place := places[minute] + step
		places = append(places, place)

		if place == 1 || place == wagons {
			step = -step
		}
	}

	// The latest minute when the stowaway from each wagon is caught.
	latest := slices.Repeat([]int{far}, wagons+1)

	for minute := len(states) - 1; minute >= 0; minute-- {
		before, after := places[minute], places[minute+1]
		next := make([]int, wagons+1)

		for own := 1; own <= wagons; own++ {
			from, to := max(1, own-1), min(wagons, own+1)

			if states[minute] == '1' {
				from, to = 1, wagons
			}

			for goal := from; goal <= to; goal++ {
				switch {
				case states[minute] == '1' && minute == len(states)-1:
					next[own] = far
				case states[minute] == '0' && (goal == before || goal == after):
					next[own] = max(next[own], minute+1)
				case goal != after:
					next[own] = max(next[own], latest[goal])
				}
			}
		}

		latest = next
	}
	if latest[start] == far {
		fmt.Println("Stowaway")

		return
	}

	fmt.Println("Controller", latest[start])
}
