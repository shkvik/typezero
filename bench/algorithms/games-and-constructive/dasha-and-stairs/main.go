package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	even, odd := shared.ReadPair()

	if shared.Abs(even-odd) <= 1 && even+odd > 0 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
