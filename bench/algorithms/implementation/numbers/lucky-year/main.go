package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	year := shared.ReadInt()
	unit := 1

	for unit*10 <= year {
		unit *= 10
	}

	fmt.Println((year/unit+1)*unit - year)
}
