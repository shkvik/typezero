package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	for range shared.ReadInt() {
		low, high := shared.ReadPair()
		size := high - low + 1
		divisors := make([]int, high+1)
		bad := 0

		for divisor := low; divisor <= high; divisor++ {
			for number := 2 * divisor; number <= high; number += divisor {
				bad += divisors[number]
				divisors[number]++
			}
		}

		bad += max(0, high/6-(low+2)/3+1)
		bad += max(0, high/15-(low+5)/6+1)
		fmt.Println(size*(size-1)*(size-2)/6 - bad)
	}
}
