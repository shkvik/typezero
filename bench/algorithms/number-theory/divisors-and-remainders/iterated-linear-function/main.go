package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

type linear struct {
	a, b int
}

func (l linear) at(x int) int {
	return (l.a*x + l.b) % modulo
}

func (l linear) after(first linear) linear {
	return linear{l.a * first.a % modulo, l.at(first.b)}
}

func (l linear) repeated(times int) linear {
	if times == 0 {
		return linear{1, 0}
	}

	half := l.repeated(times / 2)
	whole := half.after(half)

	if times%2 == 0 {
		return whole
	}

	return whole.after(l)
}

func main() {
	numbers := shared.ReadInts()
	fmt.Println(linear{numbers[0], numbers[1]}.repeated(numbers[2]).at(numbers[3]))
}
