package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	parts := strings.Split(shared.ReadText(), "+")
	slices.Sort(parts)
	fmt.Println(strings.Join(parts, "+"))
}
