package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	count, fine := shared.ReadPair()
	hooks := shared.ReadInts()
	guests := shared.ReadInt()
	slices.Sort(hooks)
	fmt.Println(shared.Sum(hooks[:min(guests, count)]) - max(0, guests-count)*fine)
}
