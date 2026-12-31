package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	numbers := shared.ReadInts()
	odd := 0

	for _, number := range numbers {
		odd += number % 2
	}

	wanted := 0

	if odd == 1 {
		wanted = 1
	}

	fmt.Println(slices.IndexFunc(numbers, func(number int) bool { return number%2 == wanted }) + 1)
}
