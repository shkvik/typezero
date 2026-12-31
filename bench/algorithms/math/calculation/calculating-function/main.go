package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	last := shared.ReadInt()

	if last%2 == 0 {
		fmt.Println(last / 2)
	} else {
		fmt.Println(-(last + 1) / 2)
	}
}
