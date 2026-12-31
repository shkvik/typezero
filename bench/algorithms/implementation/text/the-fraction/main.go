package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func tenPower(exponent int) int {
	result := 1

	for range exponent {
		result *= 10
	}

	return result
}

func main() {
	start, period, _ := strings.Cut(strings.TrimRight(shared.ReadText()[2:], ")"), "(")
	head, _ := strconv.Atoi(start)
	tail, _ := strconv.Atoi(period)
	nines := tenPower(len(period)) - 1
	over := head*nines + tail
	under := nines * tenPower(len(start))
	divisor := common(over, under)
	fmt.Printf("%d/%d\n", over/divisor, under/divisor)
}
