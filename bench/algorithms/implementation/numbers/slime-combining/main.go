package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count := shared.ReadInt()

	for bit := 20; bit >= 0; bit-- {
		if count>>bit&1 == 1 {
			fmt.Print(bit+1, " ")
		}
	}
}
