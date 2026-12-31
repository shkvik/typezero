package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sides := shared.ReadInts()
	whole := shared.Sum(sides[:3])
	fmt.Println(whole*whole - sides[0]*sides[0] - sides[2]*sides[2] - sides[4]*sides[4])
}
