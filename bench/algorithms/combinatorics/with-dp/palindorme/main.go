package main

import (
	"algorithms/shared"
	"fmt"
)

type counting struct {
	modulo int
	choose [][]int
	twos   []int
	// The sets of different words, all of the words and those where nothing can be made into a palindrome,
	// by their number and by the bits that they use.
	distinct, all, strong [][]int
}

func newTable(rows, columns int) [][]int {
	table := make([][]int, rows)

	for row := range table {
		table[row] = make([]int, columns)
	}

	return table
}

func newCounting(length, digits, modulo int) *counting {
	most := max(length, digits) + 1
	c := &counting{modulo: modulo, choose: newTable(most+1, most+1), twos: []int{1}}

	for index := range most * most {
		c.twos = append(c.twos, c.twos[index]*2%modulo)
	}

	for row := range c.choose {
		c.choose[row][0] = 1

		for taken := 1; taken <= row; taken++ {
			c.choose[row][taken] = (c.choose[row-1][taken-1] + c.choose[row-1][taken]) % modulo
		}
	}

	c.distinct, c.all = newTable(length+1, digits+1), newTable(length+1, digits+1)
	c.strong = newTable(length+1, digits+1)

	return c
}

func (c *counting) fill() {
	for size, row := range c.all {
		for used := range row {
			distinct, all := 0, 0

			for part := 0; part <= used; part++ {
				sign := c.choose[used][part]

				if (used-part)%2 == 1 {
					sign = c.modulo - sign
				}

				falling := 1

				for index := 1; index <= size; index++ {
					falling = falling * ((c.twos[part] - index + c.modulo) % c.modulo) % c.modulo
				}

				distinct = (distinct + sign*falling) % c.modulo
				all = (all + sign*c.twos[part*size]) % c.modulo
			}

			c.distinct[size][used], c.all[size][used] = distinct, all
		}
	}

	for size, row := range c.strong {
		for used := range row {
			bad := 0

			for inner := range size {
				bad += c.extended(size, used, inner)
			}

			row[used] = (c.all[size][used] - bad%c.modulo + c.modulo) % c.modulo
		}
	}
}

func (c *counting) extended(size, used, inner int) int {
	sum := 0

	for part := range used {
		first := c.strong[inner][part] * c.choose[used][part] % c.modulo
		second := c.twos[part*(size-inner)] * c.distinct[size-inner][used-part] % c.modulo
		sum = (sum + first*second) % c.modulo
	}

	return sum * c.choose[size][inner] % c.modulo
}

func main() {
	length, digits, modulo := shared.ReadTriple()
	c := newCounting(length, digits, modulo)
	c.fill()
	total := 0

	for used := 0; used <= digits; used++ {
		count := c.strong[length][used]

		if length%2 == 1 {
			count = (count + c.extended(length, used, length-1)) % modulo
		}

		total = (total + count*c.choose[digits][used]) % modulo
	}

	fmt.Println(total)
}
