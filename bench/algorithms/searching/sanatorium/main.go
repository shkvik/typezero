package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	breakfasts, dinners, suppers := shared.ReadTriple()
	most := max(breakfasts, dinners, suppers)
	fmt.Println(max(0, most-1-breakfasts) + max(0, most-1-dinners) + max(0, most-1-suppers))
}
