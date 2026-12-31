package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	books := shared.ReadInt()
	digits := 0

	for start := 1; start <= books; start *= 10 {
		digits += books - start + 1
	}

	fmt.Println(digits)
}
