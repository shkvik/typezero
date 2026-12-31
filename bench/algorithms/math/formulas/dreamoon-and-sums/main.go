package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	const modulo = 1_000_000_007
	limit, divisor := shared.ReadPair()
	rests := divisor * (divisor - 1) / 2 % modulo
	factors := limit * (limit + 1) / 2 % modulo
	fmt.Println(rests * ((factors*divisor + limit) % modulo) % modulo)
}
