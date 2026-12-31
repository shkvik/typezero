package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left, needed := shared.ReadPair()
	hours := 0

	for left >= needed {
		hours += needed
		left -= needed - 1
	}

	fmt.Println(hours + left)
}
