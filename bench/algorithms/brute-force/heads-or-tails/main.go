package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	x, y, a, b := numbers[0], numbers[1], numbers[2], numbers[3]
	outcomes := [][2]int{}

	for vasya := a; vasya <= x; vasya++ {
		for petya := b; petya <= min(y, vasya-1); petya++ {
			outcomes = append(outcomes, [2]int{vasya, petya})
		}
	}

	fmt.Println(len(outcomes))

	for _, outcome := range outcomes {
		fmt.Println(outcome[0], outcome[1])
	}
}
