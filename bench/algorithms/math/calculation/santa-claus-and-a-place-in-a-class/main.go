package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, desks, number := shared.ReadTriple()
	place := number - 1
	side := "LR"[place%2 : place%2+1]
	fmt.Println(place/(2*desks)+1, place%(2*desks)/2+1, side)
}
