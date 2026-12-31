package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	digits := shared.ReadText()
	fours := strings.Count(digits, "4")
	sevens := strings.Count(digits, "7")

	switch {
	case fours+sevens == 0:
		fmt.Println(-1)
	case fours >= sevens:
		fmt.Println(4)
	default:
		fmt.Println(7)
	}
}
