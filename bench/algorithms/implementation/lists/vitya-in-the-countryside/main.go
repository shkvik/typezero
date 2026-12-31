package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	days := shared.ReadInt()
	sizes := shared.ReadInts()
	last := sizes[days-1]

	switch {
	case last == 15:
		fmt.Println("DOWN")
	case last == 0:
		fmt.Println("UP")
	case days == 1:
		fmt.Println(-1)
	case last > sizes[days-2]:
		fmt.Println("UP")
	default:
		fmt.Println("DOWN")
	}
}
