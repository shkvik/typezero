package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	small, large := 1, 2

	for large < size {
		even := large

		if small%2 == 0 {
			even = small
		}

		small += even + 1
		large += even + 1
	}
	if size == small || size == large {
		fmt.Println(1)
	} else {
		fmt.Println(0)
	}
}
