package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b, c := shared.ReadTriple()
	fmt.Println(a*b + b*c + c*a - a - b - c + 1)
}
