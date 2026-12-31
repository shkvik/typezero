package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b, c := shared.ReadTriple()
	divisors := make([]int, a*b*c+1)

	for divisor := 1; divisor < len(divisors); divisor++ {
		for number := divisor; number < len(divisors); number += divisor {
			divisors[number]++
		}
	}

	sum := 0

	for i := 1; i <= a; i++ {
		for j := 1; j <= b; j++ {
			for k := 1; k <= c; k++ {
				sum += divisors[i*j*k]
			}
		}
	}

	fmt.Println(sum % (1 << 30))
}
