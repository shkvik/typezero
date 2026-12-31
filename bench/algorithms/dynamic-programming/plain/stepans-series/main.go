package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func longest(marks string) int {
	most := 0

	for _, run := range strings.Split(marks, "Y") {
		most = max(most, len(run))
	}

	return most
}

func canBe(text string, wanted int) bool {
	for start := 0; start+wanted <= len(text); start++ {
		if strings.Contains(text[start:start+wanted], "Y") {
			continue
		}

		before := strings.ReplaceAll(text[:start], "?", "Y")
		after := strings.ReplaceAll(text[start+wanted:], "?", "Y")

		if longest(before+strings.Repeat("N", wanted)+after) == wanted {
			return true
		}
	}

	return false
}

func main() {
	_, wanted := shared.ReadPair()

	if canBe(shared.ReadText(), wanted) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
