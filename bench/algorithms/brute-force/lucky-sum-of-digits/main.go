package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	sum := shared.ReadInt()

	for fours := 0; fours*4 <= sum; fours++ {
		rest := sum - fours*4

		if rest%7 == 0 {
			fmt.Println(strings.Repeat("4", fours) + strings.Repeat("7", rest/7))

			return
		}
	}

	fmt.Println(-1)
}
