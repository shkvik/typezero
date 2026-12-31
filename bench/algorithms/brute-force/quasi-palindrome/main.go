package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	digits := []byte(strings.TrimRight(shared.ReadText(), "0"))
	backwards := slices.Clone(digits)
	slices.Reverse(backwards)

	if slices.Equal(digits, backwards) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
