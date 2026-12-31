package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	people, ahead, behind := shared.ReadTriple()
	fmt.Println(people - max(ahead+1, people-behind) + 1)
}
