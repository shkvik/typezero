package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	number, most := shared.ReadPair()
	sum := number % modulo * (most % modulo) % modulo

	for from := 1; from <= min(number, most); {
		times := number / from
		to := min(most, number/times)
		count, ends := to-from+1, from+to

		if count%2 == 0 {
			count /= 2
		} else {
			ends /= 2
		}

		line := count % modulo * (ends % modulo) % modulo
		sum = (sum + modulo - line*(times%modulo)%modulo) % modulo
		from = to + 1
	}

	fmt.Println(sum)
}
