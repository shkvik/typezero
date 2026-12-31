package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sasha, masha, price := shared.ReadTriple()
	first, second := sasha%price, masha%price
	gift := 0

	if first+second >= price {
		gift = price - max(first, second)
	}

	fmt.Println((sasha+masha)/price, gift)
}
