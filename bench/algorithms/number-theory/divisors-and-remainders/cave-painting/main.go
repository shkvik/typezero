package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number, limit := shared.ReadPair()
	divisor := 1

	for divisor <= limit && number%divisor == divisor-1 {
		divisor++
	}
	if divisor > limit {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
