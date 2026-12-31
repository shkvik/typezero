package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	_, seconds := shared.ReadPair()
	queue := shared.ReadText()

	for range seconds {
		queue = strings.ReplaceAll(queue, "BG", "GB")
	}

	fmt.Println(queue)
}
