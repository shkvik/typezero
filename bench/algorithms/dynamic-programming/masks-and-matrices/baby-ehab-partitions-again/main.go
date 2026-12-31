package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	numbers := shared.ReadInts()
	sum := shared.Sum(numbers)
	reached := make([]bool, sum+1)
	reached[0] = true
	best := 0

	for index, value := range numbers {
		for total := sum; total >= value; total-- {
			reached[total] = reached[total] || reached[total-value]
		}
		if value&-value < numbers[best]&-numbers[best] {
			best = index
		}
	}
	if sum%2 == 1 || !reached[sum/2] {
		fmt.Println(0)

		return
	}

	fmt.Println(1)
	fmt.Println(best + 1)
}
