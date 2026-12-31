package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	good := []int{2, 7, 2, 3, 3, 4, 2, 5, 1, 2}
	product := 1

	for _, digit := range shared.ReadText() {
		product *= good[digit-'0']
	}

	fmt.Println(product)
}
