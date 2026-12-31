package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	bricks, colors, changes := shared.ReadTriple()
	places := shared.NewFactorials(bricks, modulo).Choose(bricks-1, changes)
	fmt.Println(places * colors % modulo * shared.Power(colors-1, changes, modulo) % modulo)
}
