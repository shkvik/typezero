package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	red, blue := shared.ReadPair()
	fmt.Println(max(red, blue)-1, min(red, blue))
}
