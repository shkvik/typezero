package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	digits := shared.ReadText()

	for index, digit := range digits {
		if "8..3694705"[digit-'0'] != digits[len(digits)-1-index] {
			fmt.Println("No")

			return
		}
	}

	fmt.Println("Yes")
}
