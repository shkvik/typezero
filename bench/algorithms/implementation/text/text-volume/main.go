package main

import (
	"algorithms/shared"
	"fmt"
	"unicode"
)

func main() {
	shared.ReadInt()
	most := 0

	for _, word := range shared.ReadWords() {
		volume := 0

		for _, letter := range word {
			if unicode.IsUpper(letter) {
				volume++
			}
		}

		most = max(most, volume)
	}

	fmt.Println(most)
}
