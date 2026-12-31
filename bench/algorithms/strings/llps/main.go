package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"slices"
	"strings"
)

func main() {
	letters := []byte(shared.ReadText())
	largest := slices.Max(letters)
	fmt.Println(strings.Repeat(string(largest), bytes.Count(letters, []byte{largest})))
}
