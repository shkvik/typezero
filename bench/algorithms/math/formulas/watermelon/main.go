package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	weight := shared.ReadInt()

	if weight%2 == 0 && weight > 2 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
