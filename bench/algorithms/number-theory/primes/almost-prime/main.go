package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	divisors := make([]int, size+1)
	count := 0

	for number := 2; number <= size; number++ {
		if divisors[number] == 0 {
			for multiple := 2 * number; multiple <= size; multiple += number {
				divisors[multiple]++
			}
		}
		if divisors[number] == 2 {
			count++
		}
	}

	fmt.Println(count)
}
