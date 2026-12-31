package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	size := shared.ReadInt()
	numbers := make([]int, 2*size)

	for index := range size {
		numbers[index] = index + 1
	}

	for step := 2; step <= size; step++ {
		start := step - 2
		last := numbers[start]

		for place := start + step; place < start+size; place += step {
			numbers[place], last = last, numbers[place]
		}

		numbers[start+size] = last
	}

	words := make([]string, size)

	for index := range words {
		words[index] = strconv.Itoa(numbers[size-1+index])
	}

	fmt.Println(strings.Join(words, " "))
}
