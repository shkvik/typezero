package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	necklace := shared.ReadText()
	pearls := strings.Count(necklace, "o")

	if pearls == 0 || (len(necklace)-pearls)%pearls == 0 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
