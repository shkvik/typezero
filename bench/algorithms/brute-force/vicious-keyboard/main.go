package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	letters := shared.ReadText()
	best := strings.Count(letters, "VK")

	for index, letter := range letters {
		changed := "V"

		if letter == 'V' {
			changed = "K"
		}

		best = max(best, strings.Count(letters[:index]+changed+letters[index+1:], "VK"))
	}

	fmt.Println(best)
}
