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
	last := len(numbers) - 1
	numbers[0], numbers[last] = numbers[last], numbers[0]

	for _, number := range numbers {
		fmt.Print(number, " ")
	}
}
