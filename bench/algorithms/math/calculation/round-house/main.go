package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	entrances, start, walk := shared.ReadTriple()
	fmt.Println((start-1+walk%entrances+entrances)%entrances + 1)
}
