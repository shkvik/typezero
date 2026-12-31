package main

import (
	"algorithms/shared"
	"fmt"
)

func fewestOnes(value, length int) int {
	if value == 0 || length == 0 {
		return 0
	}

	ones := 0

	for range length {
		ones = ones*10 + 1
	}

	whole, rest := value/ones*length, value%ones

	if rest == 0 {
		return whole
	}

	return whole + min(fewestOnes(rest, length-1), length+fewestOnes(ones-rest, length-1))
}

func main() {
	fmt.Println(fewestOnes(shared.ReadInt(), 17))
}
