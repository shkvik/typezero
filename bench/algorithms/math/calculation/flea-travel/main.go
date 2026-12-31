package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	hassocks := shared.ReadInt()

	if hassocks&(hassocks-1) == 0 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
