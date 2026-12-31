package main

import (
	"algorithms/shared"
	"fmt"
)

func isPrime(value int) bool {
	for divisor := 2; divisor*divisor <= value; divisor++ {
		if value%divisor == 0 {
			return false
		}
	}

	return value > 1
}

func countUpTo(limit, factor int) int {
	if factor > limit || !isPrime(factor) {
		return 0
	}

	rest := limit / factor
	count := rest

	for smaller := 2; smaller < min(factor, rest+1); smaller++ {
		count -= countUpTo(rest, smaller)
	}

	return count
}

func main() {
	from, to, factor := shared.ReadTriple()
	fmt.Println(countUpTo(to, factor) - countUpTo(from-1, factor))
}
