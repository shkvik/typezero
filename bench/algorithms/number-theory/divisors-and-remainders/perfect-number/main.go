package main

import (
	"algorithms/shared"
	"fmt"
)

func digitSum(value int) int {
	sum := 0

	for ; value > 0; value /= 10 {
		sum += value % 10
	}

	return sum
}

func main() {
	number := 0

	for left := shared.ReadInt(); left > 0; {
		number++

		if digitSum(number) == 10 {
			left--
		}
	}

	fmt.Println(number)
}
