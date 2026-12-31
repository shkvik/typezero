package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	if strings.ContainsAny(shared.ReadText(), "HQ9") {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
