package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	exponent := shared.ReadInt()

	if exponent == 0 {
		fmt.Println(1)

		return
	}

	fmt.Println([]int{6, 8, 4, 2}[exponent%4])
}
