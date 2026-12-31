package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	size := shared.ReadInt()
	numbers := []int{}
	product := 1

	for number := 1; number < size; number++ {
		if common(number, size) == 1 {
			numbers = append(numbers, number)
			product = product * number % size
		}
	}
	if product != 1 {
		numbers = slices.DeleteFunc(numbers, func(number int) bool { return number == product })
	}

	fmt.Println(len(numbers))

	for _, number := range numbers {
		fmt.Print(number, " ")
	}

	fmt.Println()
}
