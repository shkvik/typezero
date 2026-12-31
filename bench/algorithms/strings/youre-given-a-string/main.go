package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	text := shared.ReadText()
	best := 0

	for from := range text {
		for to := from + 1; to <= len(text); to++ {
			if strings.Contains(text[from+1:], text[from:to]) {
				best = max(best, to-from)
			}
		}
	}

	fmt.Println(best)
}
