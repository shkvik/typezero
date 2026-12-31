package main

import (
	"fmt"
)

func inverse(value, modulo int) int {
	a, b, x, y := value, modulo, 1, 0

	for b != 0 {
		share := a / b
		a, b = b, a-share*b
		x, y = y, x-share*y
	}

	return (x%modulo + modulo) % modulo
}

// prime is a prime factor of the modulo with its powers and its exponents in the factorials.
type prime struct {
	value             int
	powers, exponents []int
}

// binomials work modulo any number: the primes of the modulo are kept apart from the factorials.
type binomials struct {
	modulo         int
	primes         []*prime
	direct, turned []int
}

func (b *binomials) include(value, count int) {
	own := &prime{value: value, powers: []int{1 % b.modulo}, exponents: []int{0}}

	for index := range count {
		own.powers = append(own.powers, own.powers[index]*value%b.modulo)
	}

	b.primes = append(b.primes, own)
}

func newBinomials(modulo, count int) *binomials {
	b := &binomials{modulo: modulo, direct: []int{1 % modulo}, turned: make([]int, count+1)}
	left := modulo

	for factor := 2; factor*factor <= left; factor++ {
		if left%factor == 0 {
			b.include(factor, count)
		}

		for left%factor == 0 {
			left /= factor
		}
	}
	if left > 1 {
		b.include(left, count)
	}

	rests := []int{1}

	for number := 1; number <= count; number++ {
		rest := number

		for _, own := range b.primes {
			times := own.exponents[number-1]

			for rest%own.value == 0 {
				rest /= own.value
				times++
			}

			own.exponents = append(own.exponents, times)
		}

		rests = append(rests, rest%modulo)
		b.direct = append(b.direct, b.direct[number-1]*rests[number]%modulo)
	}

	b.turned[count] = inverse(b.direct[count], modulo)

	for number := count - 1; number >= 0; number-- {
		b.turned[number] = b.turned[number+1] * rests[number+1] % modulo
	}

	return b
}

func (b *binomials) choose(all, taken int) int {
	if taken < 0 || taken > all {
		return 0
	}

	rest := all - taken
	result := b.direct[all] * b.turned[taken] % b.modulo * b.turned[rest] % b.modulo

	for _, own := range b.primes {
		result = result * own.powers[own.exponents[all]-own.exponents[taken]-own.exponents[rest]] % b.modulo
	}

	return result
}

func main() {
	var count, modulo, low, high int
	fmt.Scan(&count, &modulo, &low, &high)
	b := newBinomials(modulo, count)
	answer := 0

	for paying := 0; paying <= count; paying++ {
		top := min(high, paying)
		from, to := low+((paying-low)&1), top-((paying-top)&1)

		if from <= to {
			first := b.choose(paying, (paying-from)/2)
			second := b.choose(paying, (paying-to)/2-1)
			answer = (answer + b.choose(count, paying)*((first-second+modulo)%modulo)) % modulo
		}
	}

	fmt.Println(answer % modulo)
}
