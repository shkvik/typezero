package main

import (
	"algorithms/shared"
	"fmt"
)

func totient(value int) int {
	left, result := value, value

	for prime := 2; prime*prime <= left; prime++ {
		if left%prime != 0 {
			continue
		}

		result -= result / prime

		for left%prime == 0 {
			left /= prime
		}
	}
	if left > 1 {
		result -= result / left
	}

	return result
}

func main() {
	result, times := shared.ReadPair()

	for step := 0; step < (times+1)/2 && result > 1; step++ {
		result = totient(result)
	}

	fmt.Println(result % 1_000_000_007)
}
