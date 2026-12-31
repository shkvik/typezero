package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
	"strconv"
)

type key struct {
	name string
	sign int
	size float64
}

// The logarithm of the logarithm of base^exponent, with a sign for a base below 1.
func newKey(name string, base, exponent float64) key {
	if base == 1 {
		return key{name, 0, 0}
	}

	size := exponent + math.Log(math.Abs(math.Log(base)))

	if base > 1 {
		return key{name, 1, size}
	}

	return key{name, -1, -size}
}

func tower(name string, base, middle, top float64) key {
	return newKey(name, base, top*math.Log(middle))
}

func product(name string, base, one, other float64) key {
	return newKey(name, base, math.Log(one)+math.Log(other))
}

func (k key) isLess(other key) bool {
	return k.sign < other.sign || k.sign == other.sign && k.size+1e-11 < other.size
}

func main() {
	numbers := []float64{}

	for _, word := range shared.ReadWords() {
		number, _ := strconv.ParseFloat(word, 64)
		numbers = append(numbers, number)
	}

	x, y, z := numbers[0], numbers[1], numbers[2]
	powers := []key{
		tower("x^y^z", x, y, z),
		tower("x^z^y", x, z, y),
		product("(x^y)^z", x, y, z),
		product("(x^z)^y", x, z, y),
		tower("y^x^z", y, x, z),
		tower("y^z^x", y, z, x),
		product("(y^x)^z", y, x, z),
		product("(y^z)^x", y, z, x),
		tower("z^x^y", z, x, y),
		tower("z^y^x", z, y, x),
		product("(z^x)^y", z, x, y),
		product("(z^y)^x", z, y, x),
	}

	for _, own := range powers {
		if !slices.ContainsFunc(powers, own.isLess) {
			fmt.Println(own.name)

			return
		}
	}
}
