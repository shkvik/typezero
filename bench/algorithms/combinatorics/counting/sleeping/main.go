package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

type clock struct {
	hours, minutes, digits int
}

// filled says how many digits are not noughts.
func filled(value int) int {
	text := strconv.Itoa(value)

	return len(text) - strings.Count(text, "0")
}

// changes says how many times at least so many digits change on the way from nought to a number.
func changes(last, needed int) int {
	unit := 1

	for step := 1; step < needed; step++ {
		unit *= 10

		if unit > last {
			return 0
		}
	}

	return last / unit
}

func (c clock) seen(hour, minute int) int {
	turned := filled(c.minutes - 1)

	return hour*changes(c.minutes-1, c.digits) + changes(minute, c.digits) + changes(hour, c.digits-turned)
}

func main() {
	hours, minutes, digits := shared.ReadTriple()
	h1, m1 := shared.ReadPair()
	h2, m2 := shared.ReadPair()
	own := clock{hours, minutes, digits}
	result := own.seen(h2, m2) - own.seen(h1, m1)

	if h2 < h1 || h2 == h1 && m2 < m1 {
		result += own.seen(hours-1, minutes-1)

		if filled(hours-1)+filled(minutes-1) >= digits {
			result++
		}
	}

	fmt.Println(result)
}
