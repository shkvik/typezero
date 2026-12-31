package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	details, modulo := shared.ReadPair()

	for range modulo {
		details = 2 * details % modulo
	}
	if details == 0 {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
