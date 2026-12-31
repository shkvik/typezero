package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	digits := strings.TrimLeft(shared.ReadText(), "0")

	if strings.Count(digits, "0") >= 6 {
		fmt.Println("yes")
	} else {
		fmt.Println("no")
	}
}
