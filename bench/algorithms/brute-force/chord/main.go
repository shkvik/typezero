package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func has(places []int, first, second int) bool {
	for _, place := range places {
		if slices.Contains(places, (place+first)%12) && slices.Contains(places, (place+first+second)%12) {
			return true
		}
	}

	return false
}

func main() {
	notes := []string{"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "B", "H"}
	places := []int{}

	for _, word := range shared.ReadWords() {
		places = append(places, slices.Index(notes, word))
	}

	switch {
	case has(places, 4, 3):
		fmt.Println("major")
	case has(places, 3, 4):
		fmt.Println("minor")
	default:
		fmt.Println("strange")
	}
}
