package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, place := shared.ReadPair()
	scores := shared.ReadInts()
	least := max(1, scores[place-1])
	advanced := 0

	for _, score := range scores {
		if score >= least {
			advanced++
		}
	}

	fmt.Println(advanced)
}
