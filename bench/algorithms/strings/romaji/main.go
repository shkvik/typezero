package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func isVowel(letter byte) bool {
	return strings.IndexByte("aouie", letter) >= 0
}

func main() {
	letters := shared.ReadText() + "b"
	isFine := true

	for index := range len(letters) - 1 {
		isFine = isFine && (isVowel(letters[index]) || letters[index] == 'n' || isVowel(letters[index+1]))
	}
	if isFine {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
