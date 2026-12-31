package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func isBeautiful(year int) bool {
	digits := map[rune]bool{}

	for _, digit := range strconv.Itoa(year) {
		digits[digit] = true
	}

	return len(digits) == 4
}

func main() {
	year := shared.ReadInt() + 1

	for !isBeautiful(year) {
		year++
	}

	fmt.Println(year)
}
