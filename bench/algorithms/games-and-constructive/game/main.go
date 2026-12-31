package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()

	if first > second {
		fmt.Println("First")
	} else {
		fmt.Println("Second")
	}
}
