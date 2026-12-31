package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

type counting struct {
	// block is the run of ones that is needed, most are the ones that there can be at all.
	block, most int
	factorials  *shared.Factorials
}

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func (c counting) shortRuns(ones, zeros int) int {
	ways := 0

	for over := 0; over <= zeros && over*c.block <= ones; over++ {
		left := ones - over*c.block + zeros - 1
		part := c.factorials.Choose(zeros, over) * c.factorials.Choose(left, zeros-1) % modulo

		if over%2 == 1 {
			part = modulo - part
		}

		ways += part
	}

	return ways % modulo
}

func (c counting) withRun(period, times int) int {
	total := 0

	for ones := 0; ones <= period && ones*times <= c.most; ones++ {
		if ones == period {
			total++
			continue
		}

		zeros := period - ones
		marked := period * shared.Power(zeros, modulo-2, modulo) % modulo
		total += c.factorials.Choose(period, ones) - marked*c.shortRuns(ones, zeros)%modulo + modulo
	}

	return total % modulo
}

func main() {
	length, block, added := shared.ReadTriple()
	own := counting{block, block + added, shared.NewFactorials(2*length+1, modulo)}
	total := 0

	for period := 1; period <= length; period++ {
		if length%period != 0 {
			continue
		}

		times, turns := length/period, 0

		for turn := 1; turn <= times; turn++ {
			if common(turn, times) == 1 {
				turns++
			}
		}

		total = (total + own.withRun(period, times)*turns) % modulo
	}

	fmt.Println(total * shared.Power(length, modulo-2, modulo) % modulo)
}
