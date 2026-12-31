package main

import (
	"algorithms/shared"
	"fmt"
)

// largest gives the largest divisor of the sum that leaves at least so many parts, 0 if there is none.
func largest(sum, least int) int {
	best := 0

	for factor := 1; factor*factor <= sum; factor++ {
		if sum%factor != 0 {
			continue
		}

		other := sum / factor

		if other >= least {
			best = max(best, factor)
		}
		if factor >= least {
			best = max(best, other)
		}
	}

	return best
}

func main() {
	sum, count := shared.ReadPair()
	least := sum + 1

	if count < 200_000 {
		least = count * (count + 1) / 2
	}

	divisor := largest(sum, least)

	if divisor == 0 {
		fmt.Println(-1)

		return
	}

	for index := 1; index < count; index++ {
		fmt.Print(index*divisor, " ")
	}

	fmt.Println(sum - divisor*count*(count-1)/2)
}
