package main

import (
	"algorithms/shared"
	"fmt"
)

func free(length, part int) int {
	switch {
	case part == 1 || part > length:
		return length
	case part == length:
		return (length + 1) / 2
	}

	return part%2 + 1
}

func main() {
	length, letters, part := shared.ReadTriple()
	fmt.Println(shared.Power(letters, free(length, part), 1_000_000_007))
}
