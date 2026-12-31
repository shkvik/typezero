// Package shared holds what the solutions in Go share: reading the input, powers modulo a number, binomials.
package shared

import (
	"bufio"
	"os"
	"slices"
	"strconv"
	"strings"
)

var input = bufio.NewReader(os.Stdin)

func ReadText() string {
	line, _ := input.ReadString('\n')

	return strings.TrimSpace(line)
}

func ReadWords() []string {
	return strings.Fields(ReadText())
}

func ReadInts() []int {
	words := ReadWords()
	numbers := make([]int, len(words))

	for index, word := range words {
		numbers[index], _ = strconv.Atoi(word)
	}

	return numbers
}

func ReadInt() int {
	return At(ReadInts(), 0)
}

func ReadPair() (int, int) {
	numbers := ReadInts()

	return At(numbers, 0), At(numbers, 1)
}

func ReadTriple() (int, int, int) {
	numbers := ReadInts()

	return At(numbers, 0), At(numbers, 1), At(numbers, 2)
}

// At gives the number at an index, 0 outside of the list.
func At(list []int, index int) int {
	if index < 0 || index >= len(list) {
		return 0
	}

	return list[index]
}

func Sum(list []int) int {
	sum := 0

	for _, number := range list {
		sum += number
	}

	return sum
}

func Abs(value int) int {
	return max(value, -value)
}

func Power(base, exponent, modulo int) int {
	result := 1 % modulo
	square := base % modulo

	for left := exponent; left > 0; left /= 2 {
		if left%2 == 1 {
			result = result * square % modulo
		}

		square = square * square % modulo
	}

	return result
}

type Factorials struct {
	direct, inverse []int
	modulo          int
}

func NewFactorials(size, modulo int) *Factorials {
	direct := []int{1}
	inverse := []int{}

	for index := 1; index <= size; index++ {
		direct = append(direct, direct[index-1]*index%modulo)
	}

	last := Power(direct[size], modulo-2, modulo)

	for index := size; index >= 0; index-- {
		inverse = append(inverse, last)
		last = last * index % modulo
	}

	slices.Reverse(inverse)

	return &Factorials{direct, inverse, modulo}
}

func (f *Factorials) Of(size int) int {
	return f.direct[size]
}

// Arrange counts the ways to take some of all the things in order.
func (f *Factorials) Arrange(all, taken int) int {
	if taken < 0 || taken > all {
		return 0
	}

	return f.direct[all] * f.inverse[all-taken] % f.modulo
}

// Choose counts the ways to take some of all the things in any order.
func (f *Factorials) Choose(all, taken int) int {
	if taken < 0 || taken > all {
		return 0
	}

	return f.Arrange(all, taken) * f.inverse[taken] % f.modulo
}
