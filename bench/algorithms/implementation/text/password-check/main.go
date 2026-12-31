package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
	"unicode"
)

func main() {
	password := shared.ReadText()
	large := strings.IndexFunc(password, unicode.IsUpper) >= 0
	small := strings.IndexFunc(password, unicode.IsLower) >= 0
	digit := strings.IndexFunc(password, unicode.IsDigit) >= 0

	if len(password) >= 5 && large && small && digit {
		fmt.Println("Correct")
	} else {
		fmt.Println("Too weak")
	}
}
