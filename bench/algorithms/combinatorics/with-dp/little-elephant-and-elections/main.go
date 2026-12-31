package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// counts are the numbers up to the limit by the count of lucky digits.
var counts [11]int

func collect(digits string, lucky int) {
	if digits == "" {
		counts[lucky]++

		return
	}

	rest := len(digits) - 1
	limit := int(digits[0] - '0')

	for digit := 0; digit <= limit; digit++ {
		now := lucky

		if digit == 4 || digit == 7 {
			now++
		}
		if digit == limit {
			collect(digits[1:], now)
			continue
		}

		ways := 1

		for more := 0; more <= rest; more++ {
			own := ways

			for range rest - more {
				own *= 8
			}

			counts[now+more] += own
			ways = ways * 2 * (rest - more) / (more + 1)
		}
	}
}

func assign(party, left int) int {
	if party == 6 {
		return 1
	}

	total := 0

	for lucky := 0; lucky <= left; lucky++ {
		if count := counts[lucky]; count > 0 {
			counts[lucky]--
			total = (total + count%modulo*assign(party+1, left-lucky)) % modulo
			counts[lucky]++
		}
	}

	return total
}

func main() {
	collect(shared.ReadText(), 0)
	counts[0]--
	answer := 0

	for lucky := 1; lucky <= 10; lucky++ {
		answer = (answer + counts[lucky]%modulo*assign(0, lucky-1)) % modulo
	}

	fmt.Println(answer)
}
