package main

import (
	"algorithms/shared"
	"fmt"
)

func ones(value, start, length, from, to int) int {
	if value == 0 || start > to || start+length-1 < from {
		return 0
	}
	if length == 1 {
		return value
	}

	half := length / 2
	middle := start + half
	sum := ones(value/2, start, half, from, to) + ones(value/2, middle+1, half, from, to)

	if middle >= from && middle <= to {
		sum += value % 2
	}

	return sum
}

func main() {
	number, from, to := shared.ReadTriple()
	whole := 1

	for whole <= number {
		whole *= 2
	}

	fmt.Println(ones(number, 1, whole-1, from, to))
}
