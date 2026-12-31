package main

import (
	"algorithms/shared"
	"fmt"
)

const most = 2_000_000_000

func choose(all, taken int) int {
	result := 1

	for index := range taken {
		result = result * (all - index) / (index + 1)

		if result > most {
			return most
		}
	}

	return result
}

// prices are the ones of the two letters.
type prices struct {
	small, large int
}

func (p prices) nodes(limit int) int {
	count := 0

	for level := 0; level*p.large <= limit && count < most; level++ {
		count += choose((limit-level*p.large)/p.small+level+1, level+1)
	}

	return count
}

func (p prices) cost(limit int) int {
	sum := 0

	for level := 0; level*p.large <= limit; level++ {
		smalls := (limit - level*p.large) / p.small
		count := choose(smalls+level+1, level+1)
		sum += count * smalls / (level + 2) * (level + 1) * p.small
		sum += count * (level*p.large + p.small + p.large)
	}

	return sum
}

func main() {
	letters, zero, one := shared.ReadTriple()
	own, inner := prices{min(zero, one), max(zero, one)}, letters-1

	if own.small == 0 {
		fmt.Println(own.large * inner)

		return
	}

	low, high := -1, own.small*inner+1

	for high-low > 1 {
		middle := low + (high-low)/2

		if own.nodes(middle) <= inner {
			low = middle
		} else {
			high = middle
		}
	}

	fmt.Println(own.cost(low) + (inner-own.nodes(low))*(low+1+own.small+own.large))
}
