package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, patience := shared.ReadPair()
	factorials := shared.NewFactorials(size, modulo)
	// The orders of each length where the search does not stop, over all the orders.
	shares := []int{1}
	window, good := 1, 1

	for length := 1; length < size; length++ {
		share := window * shared.Power(length, modulo-2, modulo) % modulo
		shares = append(shares, share)
		good = (good + share) % modulo
		window += share

		if length >= patience {
			window += modulo - shares[length-patience]
		}

		window %= modulo
	}

	right := good * factorials.Of(size-1) % modulo
	fmt.Println((factorials.Of(size) - right + modulo) % modulo)
}
