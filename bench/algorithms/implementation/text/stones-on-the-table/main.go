package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	stones := shared.ReadText()
	taken := 0

	for index := 1; index < len(stones); index++ {
		if stones[index] == stones[index-1] {
			taken++
		}
	}

	fmt.Println(taken)
}
