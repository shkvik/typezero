package main

import (
	"algorithms/shared"
	"fmt"
)

func points(cost, minute int) int {
	return max(3*cost/10, cost-cost/250*minute)
}

func main() {
	numbers := shared.ReadInts()
	misha := points(numbers[0], numbers[2])
	vasya := points(numbers[1], numbers[3])

	switch {
	case misha > vasya:
		fmt.Println("Misha")
	case misha < vasya:
		fmt.Println("Vasya")
	default:
		fmt.Println("Tie")
	}
}
