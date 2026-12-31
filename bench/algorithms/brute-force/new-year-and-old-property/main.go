package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	from, to := shared.ReadPair()
	years := 0

	for length := 2; length <= 61; length++ {
		whole := 1<<length - 1

		for bit := range length - 1 {
			year := whole - 1<<bit

			if year >= from && year <= to {
				years++
			}
		}
	}

	fmt.Println(years)
}
