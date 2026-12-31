package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	heroes, health := shared.ReadPair()
	factorials := shared.NewFactorials(heroes, modulo)
	ways := make([][]int, heroes+1)

	for alive := range ways {
		ways[alive] = make([]int, health+1)
	}

	for most := range ways[0] {
		ways[0][most] = 1
	}

	for alive := 2; alive <= heroes; alive++ {
		hits := alive - 1
		deaths := make([]int, alive+1)

		for left := range deaths {
			deaths[left] = factorials.Choose(alive, left) * shared.Power(hits, alive-left, modulo) % modulo
		}

		for most := 1; most <= health; most++ {
			if most <= hits {
				ways[alive][most] = shared.Power(most, alive, modulo)
				continue
			}

			sum := 0

			for left, death := range deaths {
				sum = (sum + death*ways[left][most-hits]) % modulo
			}

			ways[alive][most] = sum
		}
	}

	fmt.Println(ways[heroes][health])
}
