package main

import (
	"algorithms/shared"
	"fmt"
)

func digitSum(value int) int {
	sum := 0

	for rest := value; rest > 0; rest /= 10 {
		sum += rest % 10
	}

	return sum
}

func main() {
	number := shared.ReadInt()
	nines := 0

	for nines*10+9 <= number {
		nines = nines*10 + 9
	}

	fmt.Println(digitSum(nines) + digitSum(number-nines))
}
