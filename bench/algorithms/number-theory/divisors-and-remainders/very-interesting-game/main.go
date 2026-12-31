package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second, modulo := shared.ReadTriple()

	for start := 1; start <= min(first, modulo); start++ {
		if (modulo-start*1_000_000_000%modulo)%modulo > second {
			fmt.Printf("1 %09d\n", start)

			return
		}
	}

	fmt.Println(2)
}
