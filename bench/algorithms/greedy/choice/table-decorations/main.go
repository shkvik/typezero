package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	red, green, blue := shared.ReadTriple()
	all := red + green + blue
	fmt.Println(min(all/3, all-max(red, green, blue)))
}
