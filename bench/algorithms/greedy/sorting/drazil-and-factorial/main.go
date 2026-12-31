package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	parts := []string{"", "", "2", "3", "322", "5", "53", "7", "7222", "7332"}
	shared.ReadInt()
	digits := []byte{}

	for _, digit := range shared.ReadText() {
		digits = append(digits, parts[digit-'0']...)
	}

	slices.Sort(digits)
	slices.Reverse(digits)
	fmt.Println(string(digits))
}
