package main

import (
	"algorithms/shared"
	"fmt"
)

func twice(letters string) int {
	best := 0

	for middle := 1; middle < len(letters); middle++ {
		one, other := letters[:middle], letters[middle:]
		common := make([][]int, len(one)+1)
		common[0] = make([]int, len(other)+1)

		for i := range one {
			common[i+1] = make([]int, len(other)+1)

			for j := range other {
				if one[i] == other[j] {
					common[i+1][j+1] = common[i][j] + 1
				} else {
					common[i+1][j+1] = max(common[i][j+1], common[i+1][j])
				}
			}
		}

		best = max(best, common[len(one)][len(other)])
	}

	return 2 * best
}

func commonOfThree(one, two, three string) int {
	depth := len(three) + 1
	row := (len(two) + 1) * depth
	cells := make([]int, (len(one)+1)*row)

	for i := 1; i <= len(one); i++ {
		for j := 1; j <= len(two); j++ {
			isPair := one[i-1] == two[j-1]

			for k := 1; k <= len(three); k++ {
				cell := i*row + j*depth + k

				if isPair && one[i-1] == three[k-1] {
					cells[cell] = cells[cell-row-depth-1] + 1
				} else {
					cells[cell] = max(cells[cell-row], cells[cell-depth], cells[cell-1])
				}
			}
		}
	}

	return cells[len(cells)-1]
}

func thrice(letters string) int {
	size, best := len(letters), 0

	for first := 1; first < size; first++ {
		for second := first + 1; second < size; second++ {
			if min(first, second-first, size-second) > best {
				best = max(best, commonOfThree(letters[:first], letters[first:second], letters[second:]))
			}
		}
	}

	return 3 * best
}

// repeats says how many times a word can be taken from the text; "later" has the next place of each letter.
func repeats(word []byte, later [][26]int) int {
	place, count := 0, 0

	for {
		for _, letter := range word {
			place = later[place][letter-'a'] + 1

			if place >= len(later) {
				return count
			}
		}

		count++
	}
}

func many(letters string) int {
	size := len(letters)
	later := make([][26]int, size+1)

	for letter := range 26 {
		later[size][letter] = size
	}

	for place := size - 1; place >= 0; place-- {
		later[place] = later[place+1]
		later[place][letters[place]-'a'] = place
	}

	best := 0
	word := []byte{}

	for start := 0; start < size; start += 16 {
		block := letters[start:min(size, start+16)]

		for mask := 1; mask < 1<<len(block); mask++ {
			word = word[:0]

			for index := range block {
				if mask>>index&1 == 1 {
					word = append(word, block[index])
				}
			}
			if count := repeats(word, later); count >= 2 {
				best = max(best, count*len(word))
			}
		}
	}

	return best
}

func main() {
	letters := shared.ReadText()
	fmt.Println(max(twice(letters), thrice(letters), many(letters)))
}
