package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count := shared.ReadInt()
	// From eleven digits on each new one adds 49 numbers.
	near := min(count, 11)
	sums := map[int]bool{}

	for one := range near + 1 {
		for five := range near - one + 1 {
			for ten := range near - one - five + 1 {
				sums[one+5*five+10*ten+50*(near-one-five-ten)] = true
			}
		}
	}

	fmt.Println(len(sums) + 49*(count-near))
}
