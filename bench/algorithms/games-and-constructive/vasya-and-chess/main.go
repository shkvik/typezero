package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	if shared.ReadInt()%2 == 0 {
		fmt.Println("white\n1 2")
	} else {
		fmt.Println("black")
	}
}
