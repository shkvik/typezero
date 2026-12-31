package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// ways are the spaces whose largest number is equal to the start of the limit, and those with a smaller one.
type ways struct {
	tight, loose int
}

func main() {
	most := shared.ReadInt()
	ranks := []ways{{1, 0}}

	for bit := 29; bit >= 0; bit-- {
		isOne := most>>bit&1 == 1
		next := make([]ways, len(ranks)+1)

		for rank := range next {
			var same, lower ways
			even, odd := 1, 0

			if rank < len(ranks) {
				same = ranks[rank]
			}
			if rank > 0 {
				lower = ranks[rank-1]
				even, odd = 1<<(rank-1), 1<<(rank-1)
			}

			tight, loose := same.tight*even, same.loose*(even+odd)+lower.loose

			if isOne {
				tight = same.tight*odd + lower.tight
				loose += same.tight * even
			}

			next[rank] = ways{tight % modulo, loose % modulo}
		}

		ranks = next
	}

	total := 0

	for _, own := range ranks {
		total += own.tight + own.loose
	}

	fmt.Println(total % modulo)
}
