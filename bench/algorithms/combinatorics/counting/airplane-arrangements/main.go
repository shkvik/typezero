package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	seats, people := shared.ReadPair()
	circle := seats + 1
	share := shared.Power(circle, modulo-2, modulo)
	fmt.Println(shared.Power(2*circle, people, modulo) * share % modulo * (circle - people) % modulo)
}
