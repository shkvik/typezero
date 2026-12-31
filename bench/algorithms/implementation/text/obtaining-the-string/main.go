package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

func main() {
	shared.ReadInt()
	letters, goal := []byte(shared.ReadText()), shared.ReadText()
	moves := []string{}

	for place := range goal {
		found := bytes.IndexByte(letters[place:], goal[place])

		if found < 0 {
			fmt.Println(-1)

			return
		}

		for step := place + found; step > place; step-- {
			moves = append(moves, strconv.Itoa(step))
		}

		letters = slices.Delete(letters, place+found, place+found+1)
		letters = slices.Insert(letters, place, goal[place])
	}

	fmt.Println(len(moves))
	fmt.Println(strings.Join(moves, " "))
}
