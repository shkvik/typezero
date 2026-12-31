package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	shared.ReadPair()
	digits, keys := shared.ReadWords(), shared.ReadWords()
	isAbsent := func(digit string) bool { return !slices.Contains(keys, digit) }
	fmt.Println(strings.Join(slices.DeleteFunc(digits, isAbsent), " "))
}
