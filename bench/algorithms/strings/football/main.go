package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	players := shared.ReadText()

	if strings.Contains(players, "0000000") || strings.Contains(players, "1111111") {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
