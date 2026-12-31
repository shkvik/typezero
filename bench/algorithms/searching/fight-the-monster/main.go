package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

type fighter struct{ health, attack, defence int }

func readFighter() fighter {
	health, attack, defence := shared.ReadTriple()

	return fighter{health, attack, defence}
}

func main() {
	yang, monster, price := readFighter(), readFighter(), readFighter()
	best := math.MaxInt

	for attack := yang.attack; attack <= 200; attack++ {
		hit := attack - monster.defence

		if hit <= 0 {
			continue
		}

		seconds := (monster.health + hit - 1) / hit

		for defence := yang.defence; defence <= 100; defence++ {
			lost := max(0, monster.attack-defence) * seconds
			health := max(0, lost+1-yang.health)
			cost := health*price.health + (attack-yang.attack)*price.attack + (defence-yang.defence)*price.defence
			best = min(best, cost)
		}
	}

	fmt.Println(best)
}
