package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	across, down := shared.Abs(numbers[2]-numbers[4]), shared.Abs(numbers[3]-numbers[5])

	if across > 4 || down > 4 || across+down >= 7 {
		fmt.Println("Second")
	} else {
		fmt.Println("First")
	}
}
