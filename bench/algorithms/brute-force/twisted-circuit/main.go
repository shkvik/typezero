package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a := shared.ReadInt()
	b := shared.ReadInt()
	c := shared.ReadInt()
	d := shared.ReadInt()
	fmt.Println(((a ^ b) & (c | d)) ^ ((b & c) | (a ^ d)))
}
