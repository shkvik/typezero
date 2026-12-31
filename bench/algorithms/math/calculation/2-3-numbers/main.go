package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	from, to := shared.ReadPair()
	found := 0

	for twos := 1; twos <= to; twos *= 2 {
		for value := twos; value <= to; value *= 3 {
			if value >= from {
				found++
			}
		}
	}

	fmt.Println(found)
}
