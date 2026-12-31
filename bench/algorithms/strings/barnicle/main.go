package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	number, exponent, _ := strings.Cut(shared.ReadText(), "e")
	whole, fraction, _ := strings.Cut(number, ".")
	shift, _ := strconv.Atoi(exponent)
	digits := fraction + strings.Repeat("0", max(0, shift-len(fraction)))
	left := strings.TrimLeft(whole+digits[:shift], "0")
	right := strings.TrimRight(digits[shift:], "0")

	if left == "" {
		left = "0"
	}
	if right != "" {
		left += "." + right
	}

	fmt.Println(left)
}
