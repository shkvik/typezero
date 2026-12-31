package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	_, visits := shared.ReadPair()
	likes, weights := shared.ReadInts(), shared.ReadInts()
	good, bad := 0, 0

	for index, weight := range weights {
		if likes[index] == 1 {
			good += weight
		} else {
			bad += weight
		}
	}

	// The chances of each number of good pictures among the visits.
	chances := []int{1}

	for visit := range visits {
		next := make([]int, visit+2)

		for added, chance := range chances {
			first, second := good+added, bad-(visit-added)

			if second < 0 {
				continue
			}

			own := chance * shared.Power(first+second, modulo-2, modulo) % modulo
			next[added+1] = (next[added+1] + own*first) % modulo
			next[added] = (next[added] + own*second) % modulo
		}

		chances = next
	}

	goodAfter, badAfter := 0, 0

	for added, chance := range chances {
		goodAfter = (goodAfter + chance*(good+added)) % modulo
		badAfter = (badAfter + chance*max(0, bad-(visits-added))) % modulo
	}

	badShare := badAfter * shared.Power(bad, modulo-2, modulo) % modulo
	shares := []int{badShare, goodAfter * shared.Power(good, modulo-2, modulo) % modulo}

	for index, weight := range weights {
		fmt.Println(weight * shares[likes[index]] % modulo)
	}
}
