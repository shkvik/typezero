package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, devices, free := shared.ReadTriple()
	filters := shared.ReadInts()
	slices.Sort(filters)
	slices.Reverse(filters)
	used := 0

	for free < devices && used < len(filters) {
		free += filters[used] - 1
		used++
	}
	if free < devices {
		used = -1
	}

	fmt.Println(used)
}
