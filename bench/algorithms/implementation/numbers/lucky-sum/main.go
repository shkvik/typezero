package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func build(value, digits int, lucky []int) []int {
	if digits > 0 {
		lucky = append(lucky, value)
	}
	if digits < 10 {
		lucky = build(value*10+4, digits+1, lucky)
		lucky = build(value*10+7, digits+1, lucky)
	}

	return lucky
}

func main() {
	from, to := shared.ReadPair()
	lucky := build(0, 0, nil)
	slices.Sort(lucky)
	answer, place := 0, from

	for _, number := range lucky {
		last := min(number, to)

		if last >= place {
			answer += number * (last - place + 1)
			place = last + 1
		}
	}

	fmt.Println(answer)
}
