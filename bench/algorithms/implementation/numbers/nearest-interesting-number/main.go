package main

import (
	"algorithms/shared"
	"fmt"
)

func digitSum(value int) int {
	if value == 0 {
		return 0
	}

	return value%10 + digitSum(value/10)
}

func main() {
	value := shared.ReadInt()

	for digitSum(value)%4 != 0 {
		value++
	}

	fmt.Println(value)
}
