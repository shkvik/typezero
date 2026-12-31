package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	numbers := shared.ReadInts()
	slices.Sort(numbers)
	least := []int{}

	for _, number := range numbers {
		if !slices.ContainsFunc(least, func(first int) bool { return number%first == 0 }) {
			least = append(least, number)
		}
	}

	fmt.Println(len(least))
}
