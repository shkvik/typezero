package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	height, level := 0, 1

	for left >= level {
		left -= level
		height++
		level += height + 1
	}

	fmt.Println(height)
}
