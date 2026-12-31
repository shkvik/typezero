package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	letters := []byte(shared.ReadText())
	result := []byte{}

	for len(letters) > 0 {
		if last := len(letters) - 1; last%2 == 1 {
			result = append(result, letters[last])
			letters = letters[:last]
		} else {
			result = append(result, letters[0])
			letters = letters[1:]
		}
	}

	slices.Reverse(result)
	fmt.Println(string(result))
}
