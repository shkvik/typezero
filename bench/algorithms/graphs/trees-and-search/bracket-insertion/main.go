package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	steps, share := shared.ReadPair()
	tenth := shared.Power(10_000, modulo-2, modulo)
	up := share * tenth % modulo
	down := (10_000 - share) * tenth % modulo
	factorials := shared.NewFactorials(steps, modulo)
	// The chances of a good row and of a pair of them after so many steps, by the balance before.
	good, pairs := make([][]int, steps+1), make([][]int, steps+1)

	for count := range steps + 1 {
		good[count], pairs[count] = make([]int, steps+2), make([]int, steps+2)
		chosen := make([]int, count+1)

		for part := range chosen {
			chosen[part] = factorials.Choose(count, part)
		}

		for balance := 0; balance+count <= steps; balance++ {
			own := 0

			if count == 0 {
				own = 1
			}

			for part := range count {
				next := up * good[part][balance+1]

				if balance > 0 {
					next += down * good[part][balance-1]
				}

				rest := factorials.Choose(count-1, part) * pairs[count-1-part][balance] % modulo
				own = (own + next%modulo*rest) % modulo
			}

			good[count][balance] = own
			both := 0

			for part, ways := range chosen {
				first := ways * good[part][balance] % modulo
				both = (both + first*good[count-part][balance]) % modulo
			}

			pairs[count][balance] = both
		}
	}

	all := 1

	for count := 1; count <= steps; count++ {
		all = all * (2*count - 1) % modulo
	}

	fmt.Println(good[steps][0] * shared.Power(all, modulo-2, modulo) % modulo)
}
