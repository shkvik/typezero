package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func gcd(first, second int) int {
	if second == 0 {
		return first
	}

	return gcd(second, first%second)
}

func totients(size int) []int {
	values := make([]int, size+1)

	for index := range values {
		values[index] = index
	}

	for prime := 2; prime <= size; prime++ {
		if values[prime] != prime {
			continue
		}

		for place := prime; place <= size; place += prime {
			values[place] -= values[place] / prime
		}
	}

	return values
}

func main() {
	total := shared.ReadInt()
	phi := totients(total)
	sum := 0

	for divisor := 1; divisor < total; divisor++ {
		for pair := 2 * divisor; pair < total; pair += divisor {
			third := total - pair
			least := third / gcd(third, divisor) * divisor
			sum = (sum + least%modulo*phi[pair/divisor]) % modulo
		}
	}

	fmt.Println(sum)
}
