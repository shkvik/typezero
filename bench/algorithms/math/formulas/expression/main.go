package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a := shared.ReadInt()
	b := shared.ReadInt()
	c := shared.ReadInt()
	fmt.Println(max(a+b+c, a*b*c, (a+b)*c, a*(b+c)))
}
