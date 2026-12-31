package main

import (
	"algorithms/shared"
	"fmt"
)

// product works for numbers up to 2^47, where int is not enough: the second factor goes in parts of 15 bits.
func product(a, b, modulo int) int {
	result := 0

	for shift := 45; shift >= 0; shift -= 15 {
		result = (result*32768 + a*(b>>shift&32767)) % modulo
	}

	return result
}

func raised(base, exponent, modulo int) int {
	result, square := 1%modulo, base%modulo

	for left := exponent; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square, modulo)
		}

		square = product(square, square, modulo)
	}

	return result
}

type prime struct {
	value, count int
	// orders has the orders of the factor modulo each power of the prime.
	orders []int
}

func primesOf(rest int) []prime {
	primes := []prime{}

	for divisor := 2; divisor*divisor <= rest; divisor++ {
		count := 0

		for rest%divisor == 0 {
			rest /= divisor
			count++
		}
		if count > 0 {
			primes = append(primes, prime{value: divisor, count: count})
		}
	}
	if rest > 1 {
		primes = append(primes, prime{value: rest, count: 1})
	}

	return primes
}

func (p prime) orderOf(factor, count int) int {
	modulo := 1

	for range count {
		modulo *= p.value
	}

	order := modulo / p.value * (p.value - 1)
	candidates := primesOf(p.value - 1)

	if count > 1 {
		candidates = append(candidates, p)
	}

	for _, own := range candidates {
		for order%own.value == 0 && raised(factor, order/own.value, modulo) == 1%modulo {
			order /= own.value
		}
	}

	return order
}

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func traps(primes []prime, size, order int) int {
	if len(primes) == 0 {
		return size / order
	}

	total := traps(primes[1:], size, order)
	power := 1

	for _, step := range primes[0].orders {
		total += traps(primes[1:], size*power*(primes[0].value-1), order/common(order, step)*step)
		power *= primes[0].value
	}

	return total
}

func main() {
	rooms, factor := shared.ReadPair()
	primes := primesOf(rooms)

	for index, own := range primes {
		for count := 1; count <= own.count; count++ {
			primes[index].orders = append(primes[index].orders, own.orderOf(factor, count))
		}
	}

	fmt.Println(traps(primes, 1, 1))
}
