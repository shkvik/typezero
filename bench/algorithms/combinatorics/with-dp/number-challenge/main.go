package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1 << 30
const size = 2001

func gcd(first, second int) int {
	if second == 0 {
		return first
	}

	return gcd(second, first%second)
}

func mobius(value int) int {
	sign := 1

	for prime := 2; prime*prime <= value; prime++ {
		if value%prime != 0 {
			continue
		}

		value /= prime
		sign = -sign

		if value%prime == 0 {
			return 0
		}
	}
	if value > 1 {
		return -sign
	}

	return sign
}

func main() {
	a, b, c := shared.ReadTriple()
	total := 0

	for first := 1; first <= a; first++ {
		var isCoprime [size]bool

		for other := range isCoprime {
			isCoprime[other] = gcd(first, other) == 1
		}

		inner := func(limit int) int {
			sum := 0

			for index := 1; index <= limit; index++ {
				if isCoprime[index] {
					sum += limit / index
				}
			}

			return sum
		}

		sum := 0

		for divisor := 1; divisor <= min(b, c); divisor++ {
			if sign := mobius(divisor); sign != 0 && isCoprime[divisor] {
				sum += sign * inner(b/divisor) * inner(c/divisor)
			}
		}

		total = (total + a/first*(sum%modulo)) % modulo
	}

	fmt.Println(total)
}
