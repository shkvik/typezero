package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	holes := map[rune]int{'0': 1, '4': 1, '6': 1, '8': 2, '9': 1, 'a': 1, 'b': 2, 'd': 1}
	sum := 0

	for _, digit := range fmt.Sprintf("%x", shared.ReadInt()) {
		sum += holes[digit]
	}

	fmt.Println(sum)
}
