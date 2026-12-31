package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	boxes, wanted := shared.ReadPair()
	flowers := shared.ReadInts()
	share := 1

	for index := 1; index < boxes; index++ {
		share = share * shared.Power(index, modulo-2, modulo) % modulo
	}

	ways := 0

	for mask := range 1 << boxes {
		left, own := wanted, share

		for index, count := range flowers {
			if mask>>index&1 == 1 {
				left -= count + 1
				own = -own
			}
		}
		if left < 0 {
			continue
		}

		for index := 1; index < boxes; index++ {
			own = own * ((left + index) % modulo) % modulo
		}

		ways += own
	}

	fmt.Println((ways%modulo + modulo) % modulo)
}
