package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	sum := 0

	for _, own := range shared.ReadInts() {
		sum += shared.Abs(own)
	}

	fmt.Println(sum)
}
