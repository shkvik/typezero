package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	kinds, boxes := shared.ReadPair()
	fmt.Println(shared.Power(shared.Power(2, boxes, modulo)-1+modulo, kinds, modulo))
}
