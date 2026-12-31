package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	var size, steps, base, modulo int
	fmt.Scan(&size, &steps, &base, &modulo)
	powers := []int{1}

	for value := base % modulo; value != 1; value = value * base % modulo {
		powers = append(powers, value)
	}

	order := len(powers)
	inverses := []int{0, 1}

	for index := 2; index <= size; index++ {
		inverses = append(inverses, (order-order/index)*inverses[order%index]%order)
	}

	result := make([]int, size)
	choose, exponent := 1, 0

	for index := range size {
		exponent = (exponent + choose) % order
		result[size-1-index] = powers[exponent]
		choose = choose * max(0, steps-index) % order * inverses[index+1] % order
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, value := range result {
		fmt.Fprint(out, value, " ")
	}
}
