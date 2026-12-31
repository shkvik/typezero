package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

// circle gives the tiles along the circle, without the empty cell.
func circle() string {
	top, bottom := shared.ReadText(), shared.ReadText()

	return strings.ReplaceAll(top+bottom[1:]+bottom[:1], "X", "")
}

func main() {
	first, second := circle(), circle()

	if strings.Contains(first+first, second) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
