package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, most := shared.ReadPair()
	total, ways := 0, 1

	for count, moved := range []int{1, 0, 1, 2, 9}[:most+1] {
		total += ways * moved
		ways = ways * (size - count) / (count + 1)
	}

	fmt.Println(total)
}
