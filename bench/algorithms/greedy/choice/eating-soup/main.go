package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	cats, left := shared.ReadPair()

	if left == 0 {
		fmt.Println(1)
	} else {
		fmt.Println(min(left, cats-left))
	}
}
