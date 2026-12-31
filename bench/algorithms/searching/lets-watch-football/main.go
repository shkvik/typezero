package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	needed, speed, length := shared.ReadTriple()
	fmt.Println(((needed-speed)*length + speed - 1) / speed)
}
