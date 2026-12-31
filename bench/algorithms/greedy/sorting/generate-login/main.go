package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	words := shared.ReadWords()
	logins := []string{}

	for size := 1; size <= len(words[0]); size++ {
		logins = append(logins, words[0][:size]+words[1][:1])
	}

	fmt.Println(slices.Min(logins))
}
