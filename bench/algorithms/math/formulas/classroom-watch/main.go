package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sum := shared.ReadInt()
	found := []int{}

	for number := max(1, sum-100); number <= sum; number++ {
		own := number

		for rest := number; rest > 0; rest /= 10 {
			own += rest % 10
		}
		if own == sum {
			found = append(found, number)
		}
	}

	fmt.Println(len(found))

	for _, number := range found {
		fmt.Println(number)
	}
}
