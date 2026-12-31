package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count := shared.ReadInt()
	last := -1_000_000

	for scooter := 1; scooter <= count; scooter++ {
		last = max(shared.ReadInt()-scooter, last+1)
		fmt.Println(last)
	}
}
