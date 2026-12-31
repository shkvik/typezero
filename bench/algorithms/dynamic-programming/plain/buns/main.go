package main

import (
	"algorithms/shared"
	"fmt"
)

func bake(earned []int, weight, price, most int) {
	for range most {
		for left := len(earned) - 1; left >= weight; left-- {
			earned[left] = max(earned[left], earned[left-weight]+price)
		}
	}
}

func main() {
	numbers := shared.ReadInts()
	dough := numbers[0]
	earned := make([]int, dough+1)
	bake(earned, numbers[2], numbers[3], dough)

	for range numbers[1] {
		stuffing := shared.ReadInts()
		bake(earned, stuffing[2], stuffing[3], stuffing[0]/stuffing[1])
	}

	fmt.Println(earned[dough])
}
