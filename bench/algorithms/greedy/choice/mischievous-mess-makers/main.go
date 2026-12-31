package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left, minutes := shared.ReadPair()
	messiness := 0

	for minute := 0; minute < minutes && left > 1; minute++ {
		messiness += 2*left - 3
		left -= 2
	}

	fmt.Println(messiness)
}
