package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	count := shared.ReadInt()
	a, b := shared.ReadPair()
	chance := a * shared.Power(b, modulo-2, modulo) % modulo
	rest := (modulo + 1 - chance) % modulo
	wins, losses := []int{1}, []int{1}

	for index := range count {
		wins = append(wins, wins[index]*chance%modulo)
		losses = append(losses, losses[index]*rest%modulo)
	}

	// The chance that some players of a size are weaker than all the others.
	above := make([]int, count+1)
	strong := []int{1}
	games := []int{0}
	above[0] = 1

	for size := 1; size <= count; size++ {
		next := make([]int, count+1)
		next[0] = 1

		for top := 1; top <= size; top++ {
			next[top] = (above[top]*wins[top] + above[top-1]*losses[size-top]) % modulo
		}

		above = next
		weak, sum := 0, 0

		for top := 1; top < size; top++ {
			share := strong[top] * above[top] % modulo
			played := top*(size-top) + top*(top-1)/2
			weak = (weak + share) % modulo
			sum = (sum + share*((played+games[top]+games[size-top])%modulo)) % modulo
		}

		whole := (modulo + 1 - weak) % modulo
		strong = append(strong, whole)

		if size == 1 {
			games = append(games, 0)
			continue
		}

		sum = (sum + whole*(size*(size-1)/2)) % modulo
		games = append(games, sum*shared.Power(weak, modulo-2, modulo)%modulo)
	}

	fmt.Println(games[count])
}
