package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	index := 0

	for _, digit := range shared.ReadText() {
		index = index*2 + 1

		if digit == '7' {
			index++
		}
	}

	fmt.Println(index)
}
