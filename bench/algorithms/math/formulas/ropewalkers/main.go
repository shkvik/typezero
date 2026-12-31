package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	numbers := shared.ReadInts()
	places, distance := numbers[:3], numbers[3]
	slices.Sort(places)
	fmt.Println(max(0, distance-places[1]+places[0]) + max(0, distance-places[2]+places[1]))
}
