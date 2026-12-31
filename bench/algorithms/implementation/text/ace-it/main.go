package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sum := 1

	for _, digit := range shared.ReadText()[1:] {
		if digit == '0' {
			sum += 9
		} else {
			sum += int(digit - '0')
		}
	}

	fmt.Println(sum)
}
