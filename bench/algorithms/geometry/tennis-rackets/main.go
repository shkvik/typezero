package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

type table struct {
	whole, closed, wide int
}

func root(value int) int {
	result := int(math.Sqrt(float64(value)))

	for result*result > value {
		result--
	}

	for (result+1)*(result+1) <= value {
		result++
	}

	return result
}

// pairs gives the holes on the two other sides that give an obtuse angle with a hole on the first one.
func (t table) pairs(place int) int {
	rest := t.whole - place
	most := 3*place*rest - 1
	middle := root(most)
	firstLow, firstHigh := place+t.closed+1, min(place+t.wide, middle)
	secondLow, secondHigh := rest+t.closed+1, rest+t.wide
	full := min(firstHigh, most/secondHigh)
	count := max(0, full-firstLow+1) * (secondHigh - secondLow + 1)

	for first := max(firstLow, full+1); first <= firstHigh; first++ {
		last := most / first

		if last < secondLow {
			break
		}

		count += last - secondLow + 1
	}

	start := max(firstLow, middle+1)

	for second := secondLow; second <= min(middle, secondHigh); second++ {
		last := min(place+t.wide, most/second)

		if last < start {
			break
		}

		count += last - start + 1
	}

	return count
}

func main() {
	holes, closed := shared.ReadPair()
	own := table{holes + 1, closed, holes - closed}
	total := 0

	for place := closed + 1; place <= min(own.wide, own.whole/2); place++ {
		if 2*place == own.whole {
			total += own.pairs(place)
		} else {
			total += 2 * own.pairs(place)
		}
	}

	fmt.Println(3 * total)
}
