package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	for range shared.ReadInt() {
		_, tide, most := shared.ReadTriple()
		period := 2 * tide
		// The moments of the tide when one can stand in the place.
		isDry := slices.Repeat([]bool{true}, period)

		for _, depth := range shared.ReadInts() {
			next := make([]bool, period)

			for round := range 2 * period {
				time := round % period
				before := (time + period - 1) % period

				if depth+min(time, period-time) <= most && (isDry[before] || next[before]) {
					next[time] = true
				}
			}

			isDry = next
		}
		if slices.Contains(isDry, true) {
			fmt.Println("Yes")
		} else {
			fmt.Println("No")
		}
	}
}
