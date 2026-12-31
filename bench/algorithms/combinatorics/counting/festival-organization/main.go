package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// surd is the number a + b * sqrt(5).
type surd struct {
	a, b int
}

func (s surd) times(other surd) surd {
	return surd{
		(s.a*other.a + s.b*other.b%modulo*5) % modulo,
		(s.a*other.b + s.b*other.a) % modulo,
	}
}

func (s surd) minus(other surd) surd {
	return surd{(s.a - other.a + modulo) % modulo, (s.b - other.b + modulo) % modulo}
}

func (s surd) scaled(factor int) surd {
	return surd{s.a * factor % modulo, s.b * factor % modulo}
}

func (s surd) powered(exponent int) surd {
	result := surd{1, 0}

	for left := exponent; left > 0; left /= 2 {
		if left%2 == 1 {
			result = result.times(s)
		}

		s = s.times(s)
	}

	return result
}

func (s surd) inverse() surd {
	norm := s.a*s.a - s.b*s.b%modulo*5
	reduced := (norm%modulo + modulo) % modulo

	return surd{s.a, (modulo - s.b) % modulo}.scaled(shared.Power(reduced, modulo-2, modulo))
}

func seriesSum(ratio surd, from, to int) surd {
	one := surd{1, 0}

	if ratio == one {
		return surd{(to - from + 1) % modulo, 0}
	}

	top := ratio.powered(to + 1).minus(ratio.powered(from))

	return top.times(ratio.minus(one).inverse())
}

// fallingFactorial gives the coefficients of x * (x - 1) * ... with so many factors.
func fallingFactorial(count int) []int {
	terms := []int{1}

	for step := range count {
		next := make([]int, len(terms)+1)

		for index, term := range terms {
			next[index+1] = (next[index+1] + term) % modulo
			next[index] = (next[index] + term*(modulo-step)) % modulo
		}

		terms = next
	}

	return terms
}

func main() {
	count, from, to := shared.ReadTriple()
	factorials := shared.NewFactorials(count, modulo)
	half := (modulo + 1) / 2
	phi, psi := surd{half, half}, surd{half, modulo - half}
	root := surd{0, 1}.inverse()
	total := 0

	for degree, factor := range fallingFactorial(count) {
		sum := surd{}

		for first := 0; first <= degree; first++ {
			ratio := phi.powered(first).times(psi.powered(degree - first))
			minus := factorials.Choose(degree, first)

			if (degree-first)%2 == 0 {
				minus = modulo - minus
			}

			sum = sum.minus(seriesSum(ratio, from+2, to+2).scaled(minus))
		}

		total = (total + factor*sum.times(root.powered(degree)).a) % modulo
	}

	fmt.Println(total * shared.Power(factorials.Of(count), modulo-2, modulo) % modulo)
}
