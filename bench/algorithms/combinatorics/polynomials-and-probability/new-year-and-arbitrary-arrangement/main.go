package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	wanted, first, second := shared.ReadTriple()
	share := shared.Power(first+second, modulo-2, modulo)
	chanceA, chanceB := first*share%modulo, second*share%modulo
	ratio := first * shared.Power(second, modulo-2, modulo) % modulo
	expected := make([][]int, wanted+1)

	for letters := wanted; letters >= 1; letters-- {
		expected[letters] = make([]int, wanted+1)

		for pairs := wanted; pairs >= 0; pairs-- {
			if letters+pairs >= wanted {
				expected[letters][pairs] = (letters + pairs + ratio) % modulo
			} else {
				own := chanceA*expected[letters+1][pairs] + chanceB*expected[letters][pairs+letters]
				expected[letters][pairs] = own % modulo
			}
		}
	}

	fmt.Println(expected[1][0])
}
