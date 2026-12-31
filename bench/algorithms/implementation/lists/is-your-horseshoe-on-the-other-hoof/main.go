package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	colors := map[int]bool{}

	for _, color := range shared.ReadInts() {
		colors[color] = true
	}

	fmt.Println(4 - len(colors))
}
