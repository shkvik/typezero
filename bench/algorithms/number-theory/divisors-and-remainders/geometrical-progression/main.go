package main

import (
	"algorithms/shared"
	"fmt"
)

func gcd(a, b int) int {
	if b == 0 {
		return a
	}

	return gcd(b, a%b)
}

func solve(length, low, high int) int {
	width := high - low + 1

	switch {
	case length == 1:
		return width
	case length == 2:
		return width * (width - 1)
	case length > 24:
		return 0
	}

	powers := []int{0}

	for base := 1; ; base++ {
		power := 1

		for index := 1; index < length && power <= high; index++ {
			power *= base
		}
		if power > high {
			break
		}

		powers = append(powers, power)
	}

	total := 0

	for p, top := range powers {
		for q := 1; q < p; q++ {
			if gcd(p, q) == 1 {
				total += max(0, high/top-(low+powers[q]-1)/powers[q]+1)
			}
		}
	}

	return 2 * total
}

func main() {
	fmt.Println(solve(shared.ReadTriple()))
}
