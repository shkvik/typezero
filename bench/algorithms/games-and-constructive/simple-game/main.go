package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, chosen := shared.ReadPair()

	switch {
	case count == 1:
		fmt.Println(1)
	case chosen-1 >= count-chosen:
		fmt.Println(chosen - 1)
	default:
		fmt.Println(chosen + 1)
	}
}
