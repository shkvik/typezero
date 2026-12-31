package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length := shared.ReadInt()
	text := shared.ReadText()

	for half := length / 2; half > 0; half-- {
		if text[:half] == text[half:2*half] {
			fmt.Println(length - half + 1)

			return
		}
	}

	fmt.Println(length)
}
