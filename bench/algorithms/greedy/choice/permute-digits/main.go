package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	first, second := []byte(shared.ReadText()), shared.ReadText()
	slices.Sort(first)
	left := string(first)

	if len(left) < len(second) {
		slices.Reverse(first)
		fmt.Println(string(first))

		return
	}

	answer := ""

	for left != "" {
		taken := len(left) - 1

		for answer+left[taken:taken+1]+left[:taken]+left[taken+1:] > second {
			taken--
		}

		answer += left[taken : taken+1]
		left = left[:taken] + left[taken+1:]
	}

	fmt.Println(answer)
}
