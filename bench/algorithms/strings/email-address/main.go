package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	text := shared.ReadText()
	last := len(text) - 1
	middle := strings.ReplaceAll(text[1:last], "dot", ".")
	fmt.Println(text[:1] + strings.Replace(middle, "at", "@", 1) + text[last:])
}
