package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	have, needed := shared.ReadInts(), shared.ReadInts()
	extra, missing := 0, 0

	for index, count := range have {
		gap := count - needed[index]

		if gap > 0 {
			extra += gap / 2
		} else {
			missing -= gap
		}
	}
	if extra >= missing {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
