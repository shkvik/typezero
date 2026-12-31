package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b, c := shared.ReadTriple()
	fmt.Println(max(0, 2*max(a, b, c)-a-b-c+1))
}
