package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	var rows, columns, low, high int
	fmt.Scan(&rows, &columns, &low, &high)
	heights := high - low + 1
	ways := shared.Power(heights, rows*columns, modulo)

	if rows*columns%2 == 0 {
		ways = (ways + heights%2) * ((modulo + 1) / 2) % modulo
	}

	fmt.Println(ways)
}
