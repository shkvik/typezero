package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	parts := strings.Split(shared.ReadText(), "@")
	last := len(parts) - 1
	isGood := last > 0 && parts[0] != "" && parts[last] != ""

	for index := 1; index < last; index++ {
		if len(parts[index]) < 2 {
			isGood = false
			break
		}

		parts[index] = parts[index][:1] + "," + parts[index][1:]
	}
	if isGood {
		fmt.Println(strings.Join(parts, "@"))
	} else {
		fmt.Println("No solution")
	}
}
