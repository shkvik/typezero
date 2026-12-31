package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	word := shared.ReadText()
	shifts := map[string]bool{}

	for shift := range word {
		shifts[word[shift:]+word[:shift]] = true
	}

	fmt.Println(len(shifts))
}
