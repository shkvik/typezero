package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	numbers := shared.ReadInts()
	size, value, x, y, m, k := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4], numbers[5]
	sums := make([]int, k+1)
	result := 0

	for index := 1; index <= size; index++ {
		for level := k; level > 1; level-- {
			sums[level] = (sums[level] + sums[level-1]) % modulo
		}

		sums[1] = (sums[1] + sums[0] + value) % modulo
		sums[0] = (sums[0] + value) % modulo
		result ^= sums[k] * index
		value = (value*x + y) % m
	}

	fmt.Println(result)
}
