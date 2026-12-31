package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	first := numbers[0]*numbers[1] + 2*numbers[3]
	second := numbers[0]*numbers[2] + 2*numbers[4]

	switch {
	case first == second:
		fmt.Println("Friendship")
	case first < second:
		fmt.Println("First")
	default:
		fmt.Println("Second")
	}
}
