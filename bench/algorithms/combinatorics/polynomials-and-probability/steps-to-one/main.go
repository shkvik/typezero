package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	most := shared.ReadInt()
	mobius := make([]int, most+1)
	mobius[1] = 1
	result := 1

	for divisor := 1; divisor <= most; divisor++ {
		sign := mobius[divisor]

		if sign == 0 {
			continue
		}

		for place := 2 * divisor; place <= most; place += divisor {
			mobius[place] -= sign
		}
		if divisor > 1 {
			count := most / divisor
			result += modulo - sign*(count*shared.Power(most-count, modulo-2, modulo)%modulo)
		}
	}

	fmt.Println(result % modulo)
}
