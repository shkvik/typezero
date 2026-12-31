package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size := shared.ReadInt()
	place := strings.Index(shared.ReadText(), "0")

	if place >= 0 {
		size = place + 1
	}

	fmt.Println(size)
}
