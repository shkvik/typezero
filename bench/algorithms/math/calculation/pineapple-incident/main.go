package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	start, period, time := shared.ReadTriple()
	passed := time - start

	if passed == 0 || passed >= period && passed%period <= 1 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
