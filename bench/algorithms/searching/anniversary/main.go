package main

import (
	"algorithms/shared"
	"fmt"
)

func largest(low, high, size int) int {
	best := 1

	for part := 1; part*part <= high; part++ {
		for _, divisor := range [2]int{part, high / part} {
			if divisor > best && high/divisor-(low-1)/divisor >= size {
				best = divisor
			}
		}
	}

	return best
}

func fibonacci(index, modulo int) (int, int) {
	if index == 0 {
		return 0, 1
	}

	a, b := fibonacci(index/2, modulo)
	even := a * ((2*b - a + modulo) % modulo) % modulo
	odd := (a*a + b*b) % modulo

	if index%2 == 0 {
		return even, odd
	}

	return odd, (even + odd) % modulo
}

func main() {
	numbers := shared.ReadInts()
	modulo := numbers[0]
	answer, _ := fibonacci(largest(numbers[1], numbers[2], numbers[3]), modulo)
	fmt.Println(answer % modulo)
}
