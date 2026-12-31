package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	digits := shared.ReadInts()
	twos, threes, fives, sixes := digits[0], digits[1], digits[2], digits[3]
	big := min(twos, fives, sixes)
	small := min(threes, twos-big)
	fmt.Println(big*256 + small*32)
}
