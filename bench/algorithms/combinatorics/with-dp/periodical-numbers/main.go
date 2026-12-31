package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

// ofLength gives the numbers of a length that are not above the limit and repeat a shorter part.
func ofLength(length, limit int) int {
	exact := make([]int, length)

	for size := 1; size < length; size++ {
		if length%size != 0 {
			continue
		}

		count := 1 << (size - 1)

		if length == bits.Len(uint(limit)) {
			start, whole := limit>>(length-size), 0

			for place := 0; place < length; place += size {
				whole = whole<<size | start
			}

			count = start - count

			if whole <= limit {
				count++
			}
		}

		for part := 1; part < size; part++ {
			if size%part == 0 {
				count -= exact[part]
			}
		}

		exact[size] = count
	}

	return shared.Sum(exact)
}

func upTo(limit int) int {
	total := 0

	for length := 1; length <= bits.Len(uint(limit)); length++ {
		total += ofLength(length, limit)
	}

	return total
}

func main() {
	low, high := shared.ReadPair()
	fmt.Println(upTo(high) - upTo(low-1))
}
