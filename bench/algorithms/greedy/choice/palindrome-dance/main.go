package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, white, black := shared.ReadTriple()
	suits := shared.ReadInts()
	prices := []int{white, black, min(white, black)}
	cost := 0

	for left := 0; 2*left < count; left++ {
		right := count - 1 - left
		one, other := suits[left], suits[right]

		switch {
		case one == 2 && left == right:
			cost += prices[2]
		case one == 2 && other == 2:
			cost += 2 * prices[2]
		case one == 2 || other == 2:
			cost += prices[min(one, other)]
		case one != other:
			fmt.Println(-1)

			return
		}
	}

	fmt.Println(cost)
}
