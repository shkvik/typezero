package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	price := shared.ReadInt()
	coin := 3

	for price%coin == 0 {
		coin *= 3
	}

	fmt.Println(price/coin + 1)
}
