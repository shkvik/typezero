package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	letters := shared.ReadText()
	isPalindrome, isSame := true, true

	for index := range letters {
		isPalindrome = isPalindrome && letters[index] == letters[len(letters)-1-index]
		isSame = isSame && letters[index] == letters[0]
	}

	switch {
	case isSame:
		fmt.Println(0)
	case isPalindrome:
		fmt.Println(len(letters) - 1)
	default:
		fmt.Println(len(letters))
	}
}
