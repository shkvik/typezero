package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := []byte(shared.ReadText()), shared.ReadText()

	for index := range first {
		if first[index] == second[index] {
			first[index] = '0'
		} else {
			first[index] = '1'
		}
	}

	fmt.Println(string(first))
}
