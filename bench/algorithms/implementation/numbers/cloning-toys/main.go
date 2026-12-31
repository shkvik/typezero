package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	copies, originals := shared.ReadPair()
	extra := copies - originals + 1

	if originals > 0 && extra >= 0 && extra%2 == 0 && (originals > 1 || extra == 0) {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
