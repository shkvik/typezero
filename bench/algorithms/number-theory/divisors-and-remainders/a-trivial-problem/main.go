package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	wanted := shared.ReadInt()
	zeros, number := 0, 0

	for zeros < wanted {
		number += 5

		for left := number; left%5 == 0; left /= 5 {
			zeros++
		}
	}
	if zeros != wanted {
		fmt.Println(0)

		return
	}

	fmt.Println(5)
	fmt.Println(number, number+1, number+2, number+3, number+4)
}
