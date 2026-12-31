package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	adults, kids := shared.ReadPair()

	if adults == 0 && kids > 0 {
		fmt.Println("Impossible")
	} else {
		fmt.Println(max(adults, kids), adults+max(0, kids-1))
	}
}
