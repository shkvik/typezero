package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	digits, answer := []byte(shared.ReadText()), shared.ReadText()
	slices.Sort(digits)
	place := slices.IndexFunc(digits, func(digit byte) bool { return digit != '0' })

	if place > 0 {
		digits[0], digits[place] = digits[place], digits[0]
	}
	if string(digits) == answer {
		fmt.Println("OK")
	} else {
		fmt.Println("WRONG_ANSWER")
	}
}
