package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

type layers struct {
	factorials *shared.Factorials
	known      map[[3]int]int
}

// ways counts the ways to link new towns with a layer where so many towns have one and two free ends.
func (l *layers) ways(news, ones, twos int) int {
	if news < 0 || ones < 0 || twos < 0 {
		return 0
	}
	if news+ones+twos == 0 {
		return 1
	}

	key := [3]int{news, ones, twos}

	if ready, isKnown := l.known[key]; isKnown {
		return ready
	}

	ways := 0

	if news > 0 {
		ways += ones * l.ways(news-1, ones-1, twos)
		ways += twos * l.ways(news-1, ones+1, twos-1)
	} else if ones > 0 {
		for inner := range twos + 1 {
			rest := l.ways(0, ones-2, twos-inner)
			ways = (ways + l.factorials.Arrange(twos, inner)*rest%modulo*(ones-1)) % modulo
		}
	} else {
		for others := 2; others < twos; others++ {
			rings := l.factorials.Arrange(twos-1, others) * ((modulo + 1) / 2) % modulo
			ways = (ways + rings*l.ways(0, 0, twos-1-others)) % modulo
		}
	}

	l.known[key] = ways % modulo

	return ways % modulo
}

func main() {
	towns := shared.ReadInt()
	sums := []int{0}

	for index, degree := range shared.ReadInts() {
		sums = append(sums, sums[index]+degree-2)
	}

	all := &layers{shared.NewFactorials(towns, modulo), map[[3]int]int{}}
	ways := make([][]int, towns+1)

	for index := range ways {
		ways[index] = make([]int, towns+1)
	}

	first := sums[1] + 2

	if first < towns {
		ways[first+1][first] = 1
	}

	answer := 0

	for done := first + 1; done <= towns; done++ {
		for last := 1; last < done; last++ {
			count := ways[done][last]

			if count == 0 {
				continue
			}

			twos := sums[done] - sums[done-last]

			if done == towns {
				answer = (answer + count*all.ways(0, last-twos, twos)) % modulo
			}

			for news := 1; done+news <= towns; news++ {
				own := count * all.ways(news, last-twos, twos)
				ways[done+news][news] = (ways[done+news][news] + own) % modulo
			}
		}
	}

	fmt.Println(answer)
}
