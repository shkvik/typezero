package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	vertices, weights := shared.ReadPair()
	factorials := shared.NewFactorials(vertices, modulo)
	// The ways to link so many vertices with the first one by the weights that were seen.
	ways := make([]int, vertices)
	ways[0] = 1

	for weight := 1; weight <= weights; weight++ {
		powers := []int{1}

		for index := range vertices * vertices {
			powers = append(powers, powers[index]*(weights-weight+1)%modulo)
		}

		next := make([]int, vertices)

		for done := range vertices {
			for added := 0; done+added < vertices; added++ {
				edges := done*added + added*(added-1)/2
				own := ways[done] * factorials.Choose(done+added, added) % modulo
				next[done+added] = (next[done+added] + own*powers[edges]) % modulo
			}
		}

		ways = next
	}

	fmt.Println(ways[vertices-1])
}
