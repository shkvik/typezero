package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadInt()
	fmt.Println(6*number*(number-1) + 1)
}
