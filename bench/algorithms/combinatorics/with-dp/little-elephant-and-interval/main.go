package main

import (
	"algorithms/shared"
	"fmt"
)

func upTo(most int) int {
	if most < 10 {
		return most
	}

	first := most

	for first >= 10 {
		first /= 10
	}

	count := most/10 + 9

	if first > most%10 {
		count--
	}

	return count
}

func main() {
	from, to := shared.ReadPair()
	fmt.Println(upTo(to) - upTo(from-1))
}
