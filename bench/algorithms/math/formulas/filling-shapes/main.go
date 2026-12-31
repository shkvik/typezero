package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length := shared.ReadInt()

	if length%2 == 0 {
		fmt.Println(1 << (length / 2))
	} else {
		fmt.Println(0)
	}
}
