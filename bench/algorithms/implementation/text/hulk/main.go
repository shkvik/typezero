package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	layers := make([]string, shared.ReadInt())

	for index := range layers {
		layers[index] = []string{"I hate", "I love"}[index%2]
	}

	fmt.Println(strings.Join(layers, " that "), "it")
}
