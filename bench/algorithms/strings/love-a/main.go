package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	text := shared.ReadText()
	fmt.Println(min(len(text), 2*strings.Count(text, "a")-1))
}
