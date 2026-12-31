package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	letters := shared.ReadText()
	last, jump := -1, 0

	for index, letter := range letters {
		if strings.ContainsRune("AEIOUY", letter) {
			jump = max(jump, index-last)
			last = index
		}
	}

	fmt.Println(max(jump, len(letters)-last))
}
