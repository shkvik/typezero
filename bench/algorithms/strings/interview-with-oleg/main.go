package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadInt()
	text := shared.ReadText()
	var result strings.Builder

	for text != "" {
		rest, isFiller := strings.CutPrefix(text, "ogo")

		if isFiller {
			for isFiller {
				rest, isFiller = strings.CutPrefix(rest, "go")
			}

			result.WriteString("***")
		} else {
			result.WriteString(text[:1])
			rest = text[1:]
		}

		text = rest
	}

	fmt.Println(result.String())
}
