package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	x, y := shared.ReadPair()
	wide, high := shared.Abs(numbers[0]-numbers[2]), shared.Abs(numbers[1]-numbers[3])

	if wide%x == 0 && high%y == 0 && (wide/x+high/y)%2 == 0 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
