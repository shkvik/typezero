package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	result, operand, sign := 0, 0, 1

	for _, symbol := range shared.ReadText() {
		switch symbol {
		case '+':
			result += sign * operand
			operand, sign = -5, 1
		case '-':
			result += sign * operand
			operand, sign = -3, -1
		default:
			operand = operand*10 + int(symbol-'0')
		}
	}

	fmt.Println(result + sign*operand)
}
