package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	skills := shared.ReadInts()
	slices.Sort(skills)
	problems := 0

	for index := 1; index < len(skills); index += 2 {
		problems += skills[index] - skills[index-1]
	}

	fmt.Println(problems)
}
