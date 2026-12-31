package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	flipped := 0

	for _, side := range shared.ReadText() {
		if strings.ContainsRune("aeiou13579", side) {
			flipped++
		}
	}

	fmt.Println(flipped)
}
