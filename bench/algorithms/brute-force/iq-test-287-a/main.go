package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	rows := []string{shared.ReadText(), shared.ReadText(), shared.ReadText(), shared.ReadText()}
	passed := false

	for row := range 3 {
		for column := range 3 {
			square := rows[row][column:column+2] + rows[row+1][column:column+2]
			passed = passed || strings.Count(square, "#") != 2
		}
	}
	if passed {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
