package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	cards := shared.ReadInt()
	fmt.Println(min(cards/11, strings.Count(shared.ReadText(), "8")))
}
