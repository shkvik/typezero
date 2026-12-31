package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	mirrored := 0

	for ; second > 0; second /= 10 {
		mirrored = mirrored*10 + second%10
	}

	fmt.Println(first + mirrored)
}
