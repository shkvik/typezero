package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	first, second := strings.ToLower(shared.ReadText()), strings.ToLower(shared.ReadText())
	fmt.Println(strings.Compare(first, second))
}
