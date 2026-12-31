package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second, between := shared.ReadTriple()
	fmt.Println(min(first+second+between, 2*(first+second), 2*(first+between), 2*(second+between)))
}
