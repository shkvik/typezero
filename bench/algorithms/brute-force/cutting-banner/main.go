package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	const word = "CODEFORCES"
	banner := shared.ReadText()
	isPossible := false

	for size := 0; size <= len(word) && len(banner) >= len(word); size++ {
		if strings.HasPrefix(banner, word[:size]) && strings.HasSuffix(banner, word[size:]) {
			isPossible = true
		}
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
