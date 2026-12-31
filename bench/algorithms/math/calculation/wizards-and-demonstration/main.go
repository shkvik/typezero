package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	people, wizards, percent := shared.ReadTriple()
	fmt.Println(max(0, (people*percent+99)/100-wizards))
}
