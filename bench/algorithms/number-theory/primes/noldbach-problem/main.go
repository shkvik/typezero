package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	limit, wanted := shared.ReadPair()
	primes := []int{}

	for value := 2; value <= limit; value++ {
		if !slices.ContainsFunc(primes, func(prime int) bool { return value%prime == 0 }) {
			primes = append(primes, value)
		}
	}

	found := 0

	for index := 1; index < len(primes); index++ {
		if slices.Contains(primes, primes[index]+primes[index-1]+1) {
			found++
		}
	}
	if found >= wanted {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
