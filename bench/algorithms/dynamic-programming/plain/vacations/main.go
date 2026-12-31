package main

import (
	"algorithms/shared"
	"fmt"
)

const far = 1000

func main() {
	shared.ReadInt()
	rest, contest, sport := 0, far, far

	for _, kind := range shared.ReadInts() {
		nextContest, nextSport := far, far

		if kind%2 == 1 {
			nextContest = min(rest, sport)
		}
		if kind >= 2 {
			nextSport = min(rest, contest)
		}

		rest, contest, sport = min(rest, contest, sport)+1, nextContest, nextSport
	}

	fmt.Println(min(rest, contest, sport))
}
