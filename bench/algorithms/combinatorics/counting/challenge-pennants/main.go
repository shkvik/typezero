package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	tables := shared.ReadInt()
	bugs := tables * (tables + 1) / 2 * (tables + 2) / 3 * (tables + 3) * (tables + 4) / 20
	features := tables * (tables + 1) * (tables + 2) / 6
	fmt.Println(bugs * features)
}
