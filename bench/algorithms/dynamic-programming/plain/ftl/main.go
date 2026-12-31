package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const never = 9_000_000_000_000_000_000

type laser struct {
	power, reload int
}

func main() {
	var lasers [2]laser

	for index := range lasers {
		lasers[index].power, lasers[index].reload = shared.ReadPair()
	}

	health, shield := shared.ReadPair()
	// The earliest time to have such damage right after shooting from both of the lasers.
	best := slices.Repeat([]int{never}, health+1)
	answer := never
	best[0] = 0

	for damage := range health {
		start := best[damage]

		if start == never {
			continue
		}

		for index, own := range lasers {
			other := lasers[1-index]

			for shots := 1; shots <= health-damage; shots++ {
				time := shots * own.reload
				others := min(health, time/other.reload)
				single := damage + shots*(own.power-shield) + others*(other.power-shield)

				if others > 0 {
					together := min(health, single+shield)
					best[together] = min(best[together], start+time)
				}
				if single >= health {
					answer = min(answer, start+time)
					break
				}
			}
		}
	}

	fmt.Println(min(answer, best[health]))
}
