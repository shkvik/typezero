package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length := shared.ReadInt()

	if length%2 == 1 {
		fmt.Println(0)

		return
	}

	fmt.Println((length/2 - 1) / 2)
}
