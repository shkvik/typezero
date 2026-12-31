package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	letters := shared.ReadText()
	size, different := len(letters), 0

	for index := range size / 2 {
		if letters[index] != letters[size-1-index] {
			different++
		}
	}
	if different == 1 || different == 0 && size%2 == 1 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
