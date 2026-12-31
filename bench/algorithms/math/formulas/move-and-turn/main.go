package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	steps := shared.ReadInt()
	half := steps/2 + 1

	if steps%2 == 0 {
		fmt.Println(half * half)
	} else {
		fmt.Println(2 * half * (half + 1))
	}
}
