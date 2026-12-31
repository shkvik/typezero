package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	number := shared.ReadInt()
	sum := 0

	for base := 2; base < number; base++ {
		for rest := number; rest > 0; rest /= base {
			sum += rest % base
		}
	}

	divisor := common(sum, number-2)
	fmt.Printf("%d/%d\n", sum/divisor, (number-2)/divisor)
}
