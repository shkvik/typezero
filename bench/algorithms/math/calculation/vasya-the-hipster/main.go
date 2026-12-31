package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	red, blue := shared.ReadPair()
	fmt.Println(min(red, blue), shared.Abs(red-blue)/2)
}
