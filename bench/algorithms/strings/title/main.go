package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func title(count int, letters []byte) string {
	last := len(letters) - 1

	for place := range letters {
		if letters[place] == '?' {
			letters[place] = letters[last-place]
		}
		if letters[last-place] != '?' && letters[last-place] != letters[place] {
			return "IMPOSSIBLE"
		}
	}

	missing := []byte{}

	for letter := byte('a'); letter < 'a'+byte(count); letter++ {
		if !slices.Contains(letters, letter) {
			missing = append(missing, letter)
		}
	}

	for place := last / 2; place >= 0; place-- {
		if letters[place] != '?' {
			continue
		}

		letter := byte('a')

		if size := len(missing); size > 0 {
			letter = missing[size-1]
			missing = missing[:size-1]
		}

		letters[place], letters[last-place] = letter, letter
	}
	if len(missing) > 0 {
		return "IMPOSSIBLE"
	}

	return string(letters)
}

func main() {
	fmt.Println(title(shared.ReadInt(), []byte(shared.ReadText())))
}
