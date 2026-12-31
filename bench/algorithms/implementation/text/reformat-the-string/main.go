package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
	"unicode"
)

func main() {
	var result strings.Builder
	isStart, needsSpace := true, false

	for _, symbol := range strings.ToLower(shared.ReadText()) {
		if !unicode.IsLetter(symbol) {
			needsSpace = true

			if symbol != ' ' {
				result.WriteRune(symbol)
				isStart = symbol == '.'
			}

			continue
		}
		if needsSpace && result.Len() > 0 {
			result.WriteByte(' ')
		}
		if isStart {
			symbol = unicode.ToUpper(symbol)
		}

		result.WriteRune(symbol)
		isStart, needsSpace = false, false
	}

	fmt.Println(result.String())
}
