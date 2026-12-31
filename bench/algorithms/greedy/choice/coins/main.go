package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	largest, sum := shared.ReadPair()
	fmt.Println((sum + largest - 1) / largest)
}
