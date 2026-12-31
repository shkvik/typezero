package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	sizes := map[int]bool{}

	for _, size := range shared.ReadInts() {
		sizes[size] = true
	}

	isPossible := false

	for size := range sizes {
		isPossible = isPossible || sizes[size+1] && sizes[size+2]
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
