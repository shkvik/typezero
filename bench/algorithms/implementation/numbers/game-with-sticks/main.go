package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	if min(shared.ReadPair())%2 == 1 {
		fmt.Println("Akshat")
	} else {
		fmt.Println("Malvika")
	}
}
