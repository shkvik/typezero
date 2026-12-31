package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, start := shared.ReadPair()
	fmt.Println(3*count + min(start-1, count-start))
}
