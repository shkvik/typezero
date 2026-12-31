package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	place := shared.ReadInt()
	fmt.Println("1001010111001010"[place-1 : place])
}
