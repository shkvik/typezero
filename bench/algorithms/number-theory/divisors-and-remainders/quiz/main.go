package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_009

func main() {
	questions, right, row := shared.ReadTriple()
	wrong := questions - right
	doubled := max(0, questions/row-wrong)
	start := row * (shared.Power(2, doubled+1, modulo) + modulo - 2)
	fmt.Println((start + right - doubled*row) % modulo)
}
