package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	left, base := shared.ReadPair()
	digits := []string{}

	for left != 0 {
		digit := (left%base + base) % base
		digits = append(digits, strconv.Itoa(digit))
		left = -(left - digit) / base
	}

	fmt.Println(len(digits))
	fmt.Println(strings.Join(digits, " "))
}
