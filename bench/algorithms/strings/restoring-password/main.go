package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
)

func main() {
	code := shared.ReadText()
	digits := make([]string, 10)

	for index := range digits {
		digits[index] = shared.ReadText()
	}

	password := ""

	for place := 0; place < 80; place += 10 {
		password += strconv.Itoa(slices.Index(digits, code[place:place+10]))
	}

	fmt.Println(password)
}
