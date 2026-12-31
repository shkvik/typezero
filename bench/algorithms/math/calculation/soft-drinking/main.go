package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	drink := numbers[1] * numbers[2] / numbers[6]
	limes := numbers[3] * numbers[4]
	salt := numbers[5] / numbers[7]
	fmt.Println(min(drink, limes, salt) / numbers[0])
}
