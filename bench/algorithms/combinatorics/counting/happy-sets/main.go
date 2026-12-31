package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	count, most := shared.ReadPair()
	factorials := shared.NewFactorials(max(count, most)+1, modulo)
	total, before := 1, 1

	for length := 1; length <= min(count, most); length++ {
		chains := shared.Power(length+1, most-length+1, modulo) * factorials.Of(length) % modulo
		own := (chains - before + modulo) % modulo
		total = (total + own*factorials.Arrange(count, length)) % modulo
		before = chains
	}

	fmt.Println(total)
}
