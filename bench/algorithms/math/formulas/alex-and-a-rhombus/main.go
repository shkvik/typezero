package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	order := shared.ReadInt()
	fmt.Println(2*order*(order-1) + 1)
}
