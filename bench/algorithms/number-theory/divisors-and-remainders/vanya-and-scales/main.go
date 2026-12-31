package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	base, left := shared.ReadPair()

	for left > 0 {
		rest := left % base

		if rest > 1 && rest < base-1 {
			fmt.Println("NO")

			return
		}

		left /= base

		if rest > 1 {
			left++
		}
	}

	fmt.Println("YES")
}
