package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	most := shared.ReadInt()
	triangles := 0

	for a := 1; a <= most; a++ {
		for b := a; b <= most; b++ {
			c := a ^ b

			if c >= b && c <= most && a+b > c {
				triangles++
			}
		}
	}

	fmt.Println(triangles)
}
