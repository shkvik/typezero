package main

import (
	"algorithms/shared"
	"fmt"
)

func fits(kind, pattern string) bool {
	if len(kind) != len(pattern) {
		return false
	}

	for index := range pattern {
		if pattern[index] != '.' && pattern[index] != kind[index] {
			return false
		}
	}

	return true
}

func main() {
	kinds := []string{"vaporeon",
		"jolteon",
		"flareon",
		"espeon",
		"umbreon",
		"leafeon",
		"glaceon",
		"sylveon"}
	shared.ReadText()
	pattern := shared.ReadText()

	for _, kind := range kinds {
		if fits(kind, pattern) {
			fmt.Println(kind)

			return
		}
	}
}
