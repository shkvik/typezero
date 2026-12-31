package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	stairs := shared.Abs(numbers[0] - numbers[1])
	waiting := shared.Abs(numbers[0] - numbers[2])
	lift := (stairs+waiting)*numbers[4] + 3*numbers[5]

	if lift <= stairs*numbers[3] {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
