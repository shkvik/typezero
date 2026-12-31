package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
)

func main() {
	shared.ReadInt()
	numbers := shared.ReadInts()
	last := 1

	for index := 1; index < len(numbers); index++ {
		sign := cmp.Compare(numbers[index], numbers[index-1])

		if sign > last {
			fmt.Println("NO")

			return
		}

		last = sign
	}

	fmt.Println("YES")
}
