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

func ties(most, first, second int) int {
	least := min(first, second)
	part := first / common(first, second)

	if part > most/second {
		return min(most, least-1)
	}

	cycle := part * second

	return most/cycle*least + min(least, most%cycle+1) - 1
}

func main() {
	most, first, second := shared.ReadTriple()
	count := ties(most, first, second)
	divisor := common(count, most)
	fmt.Printf("%d/%d\n", count/divisor, most/divisor)
}
