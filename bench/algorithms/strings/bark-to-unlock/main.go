package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	password := shared.ReadText()
	whole, first, second := false, false, false

	for range shared.ReadInt() {
		word := shared.ReadText()
		whole = whole || word == password
		first = first || word[1] == password[0]
		second = second || word[0] == password[1]
	}
	if whole || first && second {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
