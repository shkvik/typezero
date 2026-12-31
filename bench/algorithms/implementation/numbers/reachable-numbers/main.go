package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadInt()
	seen := map[int]bool{}

	for !seen[number] {
		seen[number] = true
		number++

		for number%10 == 0 {
			number /= 10
		}
	}

	fmt.Println(len(seen))
}
