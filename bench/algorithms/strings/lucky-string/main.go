package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size := shared.ReadInt()
	fmt.Println(strings.Repeat("abcd", size/4+1)[:size])
}
