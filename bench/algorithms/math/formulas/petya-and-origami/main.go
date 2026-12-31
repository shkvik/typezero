package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	friends, sheets := shared.ReadPair()
	books := 0

	for _, count := range []int{2, 5, 8} {
		books += (count*friends + sheets - 1) / sheets
	}

	fmt.Println(books)
}
