package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	price, coin := shared.ReadPair()
	count := 1

	for count*price%10 != 0 && count*price%10 != coin {
		count++
	}

	fmt.Println(count)
}
