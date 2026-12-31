package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	apartments, inhabited := shared.ReadPair()
	free := apartments - inhabited
	fmt.Println(min(1, free, inhabited), min(2*inhabited, free))
}
