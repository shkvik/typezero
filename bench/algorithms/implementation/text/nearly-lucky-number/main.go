package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	number := shared.ReadText()
	lucky := strings.Count(number, "4") + strings.Count(number, "7")

	if lucky == 4 || lucky == 7 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
