package main

import (
	"algorithms/shared"
	"fmt"
)

func gcd(first, second int) int {
	if second == 0 {
		return first
	}

	return gcd(second, first%second)
}

func main() {
	numbers := shared.ReadInts()
	common := gcd(numbers[2], numbers[3])
	across := numbers[2] / common
	down := numbers[3] / common
	fmt.Println(min(numbers[0]/across, numbers[1]/down))
}
