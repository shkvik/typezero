package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

// factor is a prime number and its power.
type factor struct {
	prime, times int
}

func factorsOf(first, second int) []factor {
	factors := []factor{}
	add := func(prime int) {
		place := slices.IndexFunc(factors, func(own factor) bool { return own.prime == prime })

		if place < 0 {
			factors = append(factors, factor{prime, 1})
		} else {
			factors[place].times++
		}
	}

	for _, left := range []int{first, second} {
		for prime := 2; prime*prime <= left; prime++ {
			for left%prime == 0 {
				add(prime)
				left /= prime
			}
		}
		if left > 1 {
			add(left)
		}
	}

	return factors
}

func solve(limit, first, second int) (int, int) {
	divisors := []int{1}
	strides := []int{}

	for _, own := range factorsOf(first, second) {
		stride := len(divisors)
		strides = append(strides, stride)

		for index := range stride * own.times {
			divisors = append(divisors, divisors[index]*own.prime)
		}
	}

	// The largest divisor of each divisor that is not above the limit.
	best := make([]int, len(divisors))
	count, xor := 0, 0

	for index, divisor := range divisors {
		largest := 1

		if divisor <= limit {
			largest = divisor
		} else {
			for _, stride := range strides {
				if stride <= index && divisor%divisors[index-stride] == 0 {
					largest = max(largest, best[index-stride])
				}
			}
		}

		best[index] = largest

		if row := divisor / largest; row <= limit {
			count++
			xor ^= row
		}
	}

	return count, xor
}

func main() {
	for range shared.ReadInt() {
		limit, first, second := shared.ReadTriple()
		fmt.Println(solve(limit, first, second))
	}
}
