package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 1_000_000_007

// chances gives the chance of each team to win against all the teams of each set.
func chances(strengths []int) [][]int {
	all := 1 << len(strengths)
	wins := make([][]int, len(strengths))

	for team, own := range strengths {
		row := make([]int, all)
		row[0] = 1

		for mask := 1; mask < all; mask++ {
			last := bits.TrailingZeros(uint(mask))
			rest := mask & (mask - 1)

			if rest == 0 {
				row[mask] = own * shared.Power(own+strengths[last], modulo-2, modulo) % modulo
			} else {
				row[mask] = row[1<<last] * row[rest] % modulo
			}
		}

		wins[team] = row
	}

	return wins
}

func beats(wins [][]int, winners, losers int) int {
	chance := 1

	for team, row := range wins {
		if winners>>team&1 == 1 {
			chance = chance * row[losers] % modulo
		}
	}

	return chance
}

func main() {
	shared.ReadInt()
	wins := chances(shared.ReadInts())
	all := 1 << len(wins)
	strong := make([]int, all)
	expected := 0

	for mask := 1; mask < all; mask++ {
		weak := 0

		for part := (mask - 1) & mask; part > 0; part = (part - 1) & mask {
			weak = (weak + strong[part]*beats(wins, part, mask^part)) % modulo
		}

		strong[mask] = (modulo + 1 - weak) % modulo
		chance := strong[mask] * beats(wins, mask, all-1-mask) % modulo
		expected = (expected + chance*bits.OnesCount(uint(mask))) % modulo
	}

	fmt.Println(expected)
}
