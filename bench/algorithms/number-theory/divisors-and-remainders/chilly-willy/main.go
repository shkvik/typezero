package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	length := shared.ReadInt()

	switch {
	case length < 3:
		fmt.Println(-1)
	case length == 3:
		fmt.Println(210)
	default:
		fmt.Printf("1%s%03d\n", strings.Repeat("0", length-4), 210-shared.Power(10, length-1, 210))
	}
}
