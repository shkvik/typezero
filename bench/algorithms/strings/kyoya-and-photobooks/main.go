package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length := len(shared.ReadText())
	fmt.Println(26*(length+1) - length)
}
