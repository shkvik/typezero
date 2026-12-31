package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	numbers := shared.ReadInts()
	fmt.Println(max(0, min(numbers[5], slices.Min(numbers[:4])-1)-numbers[4]+1))
}
