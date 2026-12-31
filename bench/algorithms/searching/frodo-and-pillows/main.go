package main

import (
	"algorithms/shared"
	"fmt"
)

func side(count, most int) int {
	if most > count {
		return count * (2*most - count - 1) / 2
	}

	return most*(most-1)/2 + count - most + 1
}

func main() {
	hobbits, pillows, bed := shared.ReadTriple()
	low, high := 1, pillows+1

	for high-low > 1 {
		middle := (low + high) / 2

		if middle+side(bed-1, middle)+side(hobbits-bed, middle) <= pillows {
			low = middle
		} else {
			high = middle
		}
	}

	fmt.Println(low)
}
