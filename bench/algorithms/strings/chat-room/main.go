package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	found := 0

	for _, letter := range shared.ReadText() {
		if found < 5 && letter == rune("hello"[found]) {
			found++
		}
	}
	if found == 5 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
