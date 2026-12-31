package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	factor, from, to := shared.ReadTriple()
	factors := make([]int, to+1)

	for prime := 2; prime <= to; prime++ {
		if factors[prime] != 0 {
			continue
		}

		for place := prime; place <= to; place += prime {
			if factors[place] == 0 {
				factors[place] = prime
			}
		}
	}

	best := make([]int, to+1)
	total, scale := 0, 1

	for girls := 2; girls <= to; girls++ {
		group := factors[girls]
		best[girls] = (girls*(group-1)/2 + best[girls/group]) % modulo

		if girls >= from {
			total = (total + scale*best[girls]) % modulo
			scale = scale * factor % modulo
		}
	}

	fmt.Println(total)
}
