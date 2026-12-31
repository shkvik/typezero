package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	eyes, mouths, faces := 0, 0, 0

	for _, letter := range shared.ReadText() {
		switch letter {
		case 'Q':
			faces += mouths
			eyes++
		case 'A':
			mouths += eyes
		}
	}

	fmt.Println(faces)
}
