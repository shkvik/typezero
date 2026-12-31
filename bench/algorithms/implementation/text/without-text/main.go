package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	answer := 0

	for _, letter := range shared.ReadText() {
		if letter >= 'A' && letter <= 'Z' {
			answer += int(letter-'A') + 1
		} else if letter >= 'a' && letter <= 'z' {
			answer -= int(letter-'a') + 1
		}
	}

	fmt.Println(answer)
}
