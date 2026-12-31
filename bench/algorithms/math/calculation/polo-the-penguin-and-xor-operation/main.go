package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

func main() {
	size := shared.ReadInt()
	numbers := slices.Repeat([]int{-1}, size+1)

	for number := size; number >= 0; number-- {
		if numbers[number] >= 0 {
			continue
		}

		whole := 1

		for whole <= number {
			whole *= 2
		}

		other := number ^ (whole - 1)
		numbers[number], numbers[other] = other, number
	}

	words := make([]string, len(numbers))

	for index, number := range numbers {
		words[index] = strconv.Itoa(number)
	}

	fmt.Println(size * (size + 1))
	fmt.Println(strings.Join(words, " "))
}
