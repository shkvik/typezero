package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	state := shared.ReadInt()
	fmt.Println(max(state, state/10, state/100*10+state%10))
}
