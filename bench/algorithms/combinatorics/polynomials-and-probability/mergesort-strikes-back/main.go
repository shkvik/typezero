package main

import (
	"algorithms/shared"
	"fmt"
)

func pieces(length, depth int) map[int]int {
	sizes := map[int]int{length: 1}

	for level := 1; level < depth; level++ {
		next := map[int]int{}

		for size, count := range sizes {
			if size <= 1 {
				next[size] += count
				continue
			}

			next[size/2] += count
			next[size-size/2] += count
		}

		sizes = next

		if len(sizes) == 1 && sizes[1] > 0 {
			break
		}
	}

	return sizes
}

func main() {
	length, depth, modulo := shared.ReadTriple()
	inverses, harmonic := []int{0, 1}, []int{0, 1}

	for index := 2; index <= 2*length+2; index++ {
		inverse := (modulo - modulo/index) * inverses[modulo%index] % modulo
		inverses = append(inverses, inverse)
		harmonic = append(harmonic, (harmonic[index-1]+inverse)%modulo)
	}

	half := inverses[2]
	between := func(first, second int) int {
		sum := first * second % modulo * half % modulo

		for place := 1; place <= first; place++ {
			sum += harmonic[place] - harmonic[place+second]
		}

		return (sum%modulo + modulo) % modulo
	}

	sizes := pieces(length, depth)
	total := 0

	for size, count := range sizes {
		inside := size * (size - 1) / 2 % modulo * half % modulo
		total = (total + inside*count) % modulo
		total = (total + count*(count-1)/2%modulo*between(size, size)) % modulo

		for other, times := range sizes {
			if other > size {
				total = (total + count*times%modulo*between(size, other)) % modulo
			}
		}
	}

	fmt.Println(total)
}
