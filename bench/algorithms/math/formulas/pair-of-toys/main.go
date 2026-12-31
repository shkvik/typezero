package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	toys, sum := shared.ReadPair()
	low := max(1, sum-toys)
	high := (sum - 1) / 2
	fmt.Println(max(0, high-low+1))
}
