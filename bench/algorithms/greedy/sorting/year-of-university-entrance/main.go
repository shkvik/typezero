package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	count := shared.ReadInt()
	years := shared.ReadInts()
	slices.Sort(years)
	fmt.Println(years[count/2])
}
