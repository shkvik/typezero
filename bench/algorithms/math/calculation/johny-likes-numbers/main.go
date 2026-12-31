package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number, divisor := shared.ReadPair()
	fmt.Println((number/divisor + 1) * divisor)
}
