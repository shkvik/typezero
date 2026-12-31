package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	yellow, blue, red := shared.ReadTriple()
	fmt.Println(3 * min(yellow+1, blue, red-1))
}
