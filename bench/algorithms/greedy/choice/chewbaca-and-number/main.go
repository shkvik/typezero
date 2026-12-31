package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	digits := []byte(shared.ReadText())

	for index, digit := range digits {
		if index > 0 || digit != '9' {
			digits[index] = min(digit, '0'+'9'-digit)
		}
	}

	fmt.Println(string(digits))
}
