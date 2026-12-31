package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	fmt.Println(max(0, slices.Max(shared.ReadInts())-25))
}
