package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 1_000_000_007

var primes = [3]int{998_244_353, 167_772_161, 469_762_049}

// transform is the number theoretic one; 3 is a primitive root of all the primes.
func transform(values []int, root, prime int) {
	size := len(values)
	shift := bits.LeadingZeros(uint(size)) + 1

	for index := 1; index < size; index++ {
		if reversed := int(bits.Reverse(uint(index)) >> shift); index < reversed {
			values[index], values[reversed] = values[reversed], values[index]
		}
	}

	for half := 1; half < size; half *= 2 {
		step := shared.Power(root, (prime-1)/(half*2), prime)

		for start := 0; start < size; start += half * 2 {
			factor := 1

			for index := start; index < start+half; index++ {
				even, odd := values[index], values[index+half]*factor%prime
				values[index] = (even + odd) % prime
				values[index+half] = (even - odd + prime) % prime
				factor = factor * step % prime
			}
		}
	}
}

func spectrum(list []int, size, prime int) []int {
	values := make([]int, size)

	for index, value := range list {
		values[index] = value % prime
	}

	transform(values, 3, prime)

	return values
}

func multiply(first, second []int, size, prime int) []int {
	result, other := spectrum(first, size, prime), spectrum(second, size, prime)

	for index, value := range other {
		result[index] = result[index] * value % prime
	}

	transform(result, shared.Power(3, prime-2, prime), prime)
	inverse := shared.Power(size, prime-2, prime)

	for index, value := range result {
		result[index] = value * inverse % prime
	}

	return result
}

// convolved finds the exact products from their rests modulo three primes.
func convolved(first, second []int) []int {
	size := 1

	for size < len(first)+len(second) {
		size *= 2
	}

	one, two, three := primes[0], primes[1], primes[2]
	var parts [3][]int

	for index, prime := range primes {
		parts[index] = multiply(first, second, size, prime)
	}

	inverseTwo := shared.Power(one, two-2, two)
	inverseThree := shared.Power(one*two%three, three-2, three)
	result := make([]int, len(first))

	for index := range result {
		a := parts[0][index]
		b := ((parts[1][index]-a)%two + two) * inverseTwo % two
		low := a + b*one
		c := ((parts[2][index]-low)%three + three) * inverseThree % three
		result[index] = (low + c*(one*two%modulo)) % modulo
	}

	return result
}

// join puts the sequences of both lengths one after the other.
func join(first, second []int, steps int) []int {
	shift, factor := shared.Power(2, steps, modulo), 1
	scaled := make([]int, len(first))

	for index, value := range first {
		scaled[index] = value * factor % modulo
		factor = factor * shift % modulo
	}

	return convolved(scaled, second)
}

func main() {
	length, size := shared.ReadPair()

	if length > size {
		fmt.Println(0)

		return
	}

	factorials := shared.NewFactorials(size, modulo)
	single := make([]int, size+1)

	for index := 1; index <= size; index++ {
		single[index] = shared.Power(factorials.Of(index), modulo-2, modulo)
	}

	current, steps := single, 1

	for bit := bits.Len(uint(length)) - 2; bit >= 0; bit-- {
		current = join(current, current, steps)
		steps *= 2

		if length>>bit&1 == 1 {
			current = join(current, single, 1)
			steps++
		}
	}

	total := 0

	for index, value := range current {
		total = (total + value*factorials.Arrange(size, index)) % modulo
	}

	fmt.Println(total)
}
