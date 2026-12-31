package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	next := 'a'
	isPossible := true

	for _, letter := range shared.ReadText() {
		isPossible = isPossible && letter <= next

		if letter == next {
			next++
		}
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
