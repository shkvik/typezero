package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	rest := strings.NewReplacer("144", "", "14", "", "1", "").Replace(shared.ReadText())

	if rest == "" {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
