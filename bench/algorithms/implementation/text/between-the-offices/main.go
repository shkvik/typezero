package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadInt()
	days := shared.ReadText()

	if strings.HasPrefix(days, "S") && strings.HasSuffix(days, "F") {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
