package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	liked := []int{}

	for number := 1; len(liked) < 1000; number++ {
		if number%3 != 0 && number%10 != 3 {
			liked = append(liked, number)
		}
	}

	for range shared.ReadInt() {
		fmt.Println(liked[shared.ReadInt()-1])
	}
}
