package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	pairs := shared.ReadInts()
	count := 0

	for index, pair := range pairs {
		if pair == 1 || shared.At(pairs, index-1) == 1 && shared.At(pairs, index+1) == 1 {
			count++
		}
	}

	fmt.Println(count)
}
