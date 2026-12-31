package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	bills := 0

	for _, bill := range []int{100, 20, 10, 5, 1} {
		bills += left / bill
		left %= bill
	}

	fmt.Println(bills)
}
