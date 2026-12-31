package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, wanted := shared.ReadPair()
	stock, given := 0, 0

	for index, candies := range shared.ReadInts() {
		stock += candies
		part := min(8, stock)
		stock -= part
		given += part

		if given >= wanted {
			fmt.Println(index + 1)

			return
		}
	}

	fmt.Println(-1)
}
