package main

import (
	"algorithms/shared"
	"fmt"
)

// All the sums are taken modulo 2^32, so they are kept in uint32.
func sumOfPowers(count, degree int) uint32 {
	line := count * (count + 1) / 2

	switch {
	case degree == 0:
		return uint32(count)
	case degree == 1:
		return uint32(line)
	case degree == 3:
		return uint32(line) * uint32(line)
	case line%3 == 0:
		return uint32(line/3) * uint32(2*count+1)
	}

	return uint32(line) * uint32((2*count+1)/3)
}

func powerOf(base, degree int) uint32 {
	result := uint32(1)

	for range degree {
		result *= uint32(base)
	}

	return result
}

type sieve struct {
	size, middle int
	primes       []int
	// points are the different values of size / k, the largest one first.
	points []int
}

func newSieve(size int) sieve {
	own := sieve{size: size}

	for (own.middle+1)*(own.middle+1) <= size {
		own.middle++
	}

	isComposite := make([]bool, own.middle+1)

	for number := 2; number <= own.middle; number++ {
		if isComposite[number] {
			continue
		}

		own.primes = append(own.primes, number)

		for other := number * number; other <= own.middle; other += number {
			isComposite[other] = true
		}
	}

	for value := size; value > 0; value = size / (size/value + 1) {
		own.points = append(own.points, value)
	}

	return own
}

func (s sieve) place(value int) int {
	if value <= s.middle {
		return len(s.points) - value
	}

	return s.size/value - 1
}

// primeSums gives the sums of the powers of the primes up to each point.
func (s sieve) primeSums(degree int) []uint32 {
	sums := make([]uint32, len(s.points))

	for index, point := range s.points {
		sums[index] = sumOfPowers(point, degree) - 1
	}

	for _, prime := range s.primes {
		weight, before := powerOf(prime, degree), sums[s.place(prime-1)]

		for index, point := range s.points {
			if point < prime*prime {
				break
			}

			sums[index] -= weight * (sums[s.place(point/prime)] - before)
		}
	}

	return sums
}

func (s sieve) part(degree int) uint32 {
	sums := s.primeSums(degree)
	part := uint32(0)

	for _, prime := range s.primes {
		count := 0

		for left := s.size / prime; left > 0; left /= prime {
			count += left
		}

		part += powerOf(prime, degree) * uint32(count)
	}

	for index, point := range s.points {
		if point <= s.middle {
			break
		}

		lower := max(s.middle, shared.At(s.points, index+1))
		part += (sums[index] - sums[s.place(lower)]) * uint32(s.size/point)
	}

	return part
}

func main() {
	numbers := shared.ReadInts()
	own := newSieve(numbers[0])
	total := uint32(0)

	for degree := range 4 {
		if own.size > 1 {
			total += own.part(degree) * uint32(numbers[4-degree])
		}
	}

	fmt.Println(total)
}
