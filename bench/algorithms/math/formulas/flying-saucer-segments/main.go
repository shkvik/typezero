package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	aliens, modulo := shared.ReadPair()
	fmt.Println((shared.Power(3, aliens, modulo) + modulo - 1) % modulo)
}
