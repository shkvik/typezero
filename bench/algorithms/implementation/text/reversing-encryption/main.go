package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	length := shared.ReadInt()
	letters := []byte(shared.ReadText())

	for size := 1; size <= length; size++ {
		if length%size == 0 {
			slices.Reverse(letters[:size])
		}
	}

	fmt.Println(string(letters))
}
