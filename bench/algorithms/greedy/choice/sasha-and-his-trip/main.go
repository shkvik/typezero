package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	cities, tank := shared.ReadPair()
	price := min(tank, cities-1)

	for city := 2; city <= cities-tank; city++ {
		price += city
	}

	fmt.Println(price)
}
