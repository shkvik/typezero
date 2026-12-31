package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	for range shared.ReadInt() {
		rating := shared.ReadInt()
		values := []int{0}

		for people := 1; people*people <= rating; people++ {
			values = append(values, people, rating/people)
		}

		slices.Sort(values)
		values = slices.Compact(values)
		fmt.Println(len(values))

		for _, value := range values {
			fmt.Print(value, " ")
		}

		fmt.Println()
	}
}
