package main

import (
	"algorithms/shared"
	"fmt"
)

func digitSum(value int) int {
	sum := 0

	for rest := value; rest > 0; rest /= 10 {
		sum += rest % 10
	}

	return sum
}

func isSmith(value int) bool {
	rest, sum := value, 0

	for factor := 2; factor*factor <= rest; factor++ {
		for rest%factor == 0 {
			rest /= factor
			sum += digitSum(factor)
		}
	}
	if rest == value {
		return false
	}
	if rest > 1 {
		sum += digitSum(rest)
	}

	return sum == digitSum(value)
}

func main() {
	wanted := shared.ReadInt()
	number := 1

	for found := 0; found < wanted; {
		number++

		if isSmith(number) {
			found++
		}
	}

	fmt.Println(number)
}
