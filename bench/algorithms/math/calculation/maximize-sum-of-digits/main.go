package main

import (
	"algorithms/shared"
	"fmt"
)

func digitSum(value int) int {
	sum := 0

	for rest := value; rest > 0; rest /= 10 {
		sum += rest % 10
	}

	return sum
}

func main() {
	number := shared.ReadInt()
	best := number

	for unit := 10; unit <= number; unit *= 10 {
		other := number/unit*unit - 1

		if digitSum(other) > digitSum(best) {
			best = other
		}
		if unit >= 1_000_000_000_000_000_000 {
			break
		}
	}

	fmt.Println(best)
}
