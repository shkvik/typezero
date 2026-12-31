package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	calls, artists, day := shared.ReadTriple()
	killed := 0

	for minute := calls; minute <= day; minute += calls {
		if minute%artists == 0 {
			killed++
		}
	}

	fmt.Println(killed)
}
