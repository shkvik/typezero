package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	months := []string{"January",
		"February",
		"March",
		"April",
		"May",
		"June",
		"July",
		"August",
		"September",
		"October",
		"November",
		"December"}
	now := slices.Index(months, shared.ReadText())
	fmt.Println(months[(now+shared.ReadInt())%12])
}
