package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	food, wine, height := shared.ReadTriple()

	if wine == 0 {
		fmt.Println(1)

		return
	}

	factorials := shared.NewFactorials(food+wine+1, modulo)
	good := 0

	for stacks := 1; stacks <= food+1 && stacks*height < wine; stacks++ {
		places := factorials.Choose(food+1, stacks)
		good = (good + places*factorials.Choose(wine-stacks*height-1, stacks-1)) % modulo
	}

	all := factorials.Choose(food+wine, wine)
	fmt.Println(good * shared.Power(all, modulo-2, modulo) % modulo)
}
