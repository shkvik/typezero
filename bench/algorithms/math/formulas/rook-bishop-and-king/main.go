package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

type piece interface {
	moves(rows, columns int) int
}

type rook struct{}
type bishop struct{}
type king struct{}

func (rook) moves(rows, columns int) int {
	if rows == 0 || columns == 0 {
		return 1
	}

	return 2
}

func (bishop) moves(rows, columns int) int {
	switch {
	case (rows+columns)%2 == 1:
		return 0
	case rows == columns:
		return 1
	}

	return 2
}

func (king) moves(rows, columns int) int {
	return max(rows, columns)
}

func main() {
	places := shared.ReadInts()
	rows, columns := shared.Abs(places[0]-places[2]), shared.Abs(places[1]-places[3])
	moves := []string{}

	for _, own := range []piece{rook{}, bishop{}, king{}} {
		moves = append(moves, strconv.Itoa(own.moves(rows, columns)))
	}

	fmt.Println(strings.Join(moves, " "))
}
