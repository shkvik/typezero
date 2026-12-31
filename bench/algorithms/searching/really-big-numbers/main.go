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
	most, difference := shared.ReadPair()
	low, high := 0, most+1

	for high-low > 1 {
		middle := (low + high) / 2

		if middle-digitSum(middle) >= difference {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(most - high + 1)
}
