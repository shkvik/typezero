package main

import (
	"algorithms/shared"
	"fmt"
)

// winningSplit gives the least number of piles that the first player can split the stones into to win, or -1.
func winningSplit(stones int) int {
	prefixes := []int{0}

	for pile := 1; pile <= stones; pile++ {
		reached := map[int]bool{}

		for parts := 2; parts*(parts+1)/2 <= pile; parts++ {
			rest := pile - parts*(parts-1)/2

			if rest%parts != 0 {
				continue
			}

			xor := prefixes[rest/parts+parts-1] ^ prefixes[rest/parts-1]

			if pile == stones && xor == 0 {
				return parts
			}

			reached[xor] = true
		}

		value := 0

		for reached[value] {
			value++
		}

		prefixes = append(prefixes, prefixes[pile-1]^value)
	}

	return -1
}

func main() {
	fmt.Println(winningSplit(shared.ReadInt()))
}
