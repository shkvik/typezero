package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	k, l, m, n := shared.ReadInt(), shared.ReadInt(), shared.ReadInt(), shared.ReadInt()
	dragons := shared.ReadInt()
	damaged := 0

	for dragon := 1; dragon <= dragons; dragon++ {
		if dragon%k == 0 || dragon%l == 0 || dragon%m == 0 || dragon%n == 0 {
			damaged++
		}
	}

	fmt.Println(damaged)
}
