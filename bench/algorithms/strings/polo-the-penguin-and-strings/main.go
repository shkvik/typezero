package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	length, distinct := shared.ReadPair()

	if distinct > length || distinct == 1 && length > 1 {
		fmt.Println(-1)
	} else if distinct == 1 {
		fmt.Println("a")
	} else {
		pairs := length - distinct + 2
		fmt.Println(strings.Repeat("ab", pairs/2+1)[:pairs] + "cdefghijklmnopqrstuvwxyz"[:distinct-2])
	}
}
