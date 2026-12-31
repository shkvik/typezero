package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	days := []string{"monday",
		"tuesday",
		"wednesday",
		"thursday",
		"friday",
		"saturday",
		"sunday"}
	from := slices.Index(days, shared.ReadText())
	to := slices.Index(days, shared.ReadText())
	gap := (to - from + 7) % 7

	if gap == 0 || gap == 2 || gap == 3 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
