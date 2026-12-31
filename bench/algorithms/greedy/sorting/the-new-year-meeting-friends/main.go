package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	houses := shared.ReadInts()
	fmt.Println(slices.Max(houses) - slices.Min(houses))
}
