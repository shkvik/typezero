package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size := shared.ReadInt()
	digits := shared.ReadText()
	isLucky := strings.Trim(digits, "47") == ""
	isEqual := strings.Count(digits[:size/2], "4") == strings.Count(digits[size/2:], "4")

	if isLucky && isEqual {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
