package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const limit = 1_000_000

func divisorsOf(goal int) []int {
	divisors := []int{}

	for divisor := 1; divisor*divisor <= goal; divisor++ {
		if goal%divisor == 0 {
			divisors = append(divisors, divisor, goal/divisor)
		}
	}

	slices.Sort(divisors)

	return slices.Compact(divisors)
}

func smallPrimes() []int {
	isComposite := make([]bool, limit+1)
	primes := []int{}

	for number := 2; number <= limit; number++ {
		if isComposite[number] {
			continue
		}

		primes = append(primes, number)

		for other := number * number; other <= limit; other += number {
			isComposite[other] = true
		}
	}

	return primes
}

// baseOf gives the prime whose power the value is, 0 if there is none.
func baseOf(value int, primes []int) int {
	for _, prime := range primes {
		if prime*prime > value {
			break
		}
		if value%prime != 0 {
			continue
		}

		for value%prime == 0 {
			value /= prime
		}
		if value == 1 {
			return prime
		}

		return 0
	}

	return value
}

func main() {
	goal := shared.ReadInt()
	divisors, primes := divisorsOf(goal), smallPrimes()
	groups := map[int][]int{}
	places := map[int]int{}

	for index, divisor := range divisors {
		places[divisor] = index

		if divisor <= 2 {
			continue
		}
		if base := baseOf(divisor-1, primes); base > 0 {
			groups[base] = append(groups[base], divisor)
		}
	}

	ways := make([]int, len(divisors))
	ways[0] = 1

	for _, list := range groups {
		for index := len(divisors) - 1; index >= 0; index-- {
			sum := 0

			for _, own := range list {
				if divisors[index]%own == 0 {
					sum += ways[places[divisors[index]/own]]
				}
			}

			ways[index] += sum
		}
	}

	fmt.Println(ways[len(ways)-1])
}
