package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, wanted, step := shared.ReadTriple()
	gap := wanted - first

	if step == 0 && gap == 0 || step != 0 && gap%step == 0 && gap/step >= 0 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
