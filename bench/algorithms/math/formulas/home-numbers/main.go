package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	houses, house := shared.ReadPair()

	if house%2 == 1 {
		fmt.Println((house + 1) / 2)
	} else {
		fmt.Println((houses-house)/2 + 1)
	}
}
