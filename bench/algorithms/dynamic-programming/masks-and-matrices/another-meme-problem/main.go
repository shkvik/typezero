package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

// marks gives for each last digit the scales of the factor that give it.
func marks(factor, scales int) [10]int {
	var result [10]int

	for scale := 1; scale <= scales; scale++ {
		result[factor*scale] |= 1 << (scale - 1)
	}

	return result
}

// fractions counts the pairs with one ratio, digit after digit from the last one.
func fractions(digits string, x, y int) int {
	scales := 9 / y
	masks := 1 << scales
	marksX, marksY := marks(x, scales), marks(y, scales)
	ways := make([]int, x*y*masks*masks*2)
	ways[0] = 1

	for index := len(digits) - 1; index >= 0; index-- {
		limit := int(digits[index] - '0')
		next := make([]int, len(ways))

		for cell, count := range ways {
			if count == 0 {
				continue
			}

			isOver, maskY, maskX := cell%2, cell/2%masks, cell/2/masks%masks
			carryY, carryX := cell/2/masks/masks%y, cell/2/masks/masks/y

			for digit := range 10 {
				ownX, ownY := carryX+digit*x, carryY+digit*y
				nextX, nextY := maskX|marksX[ownX%10], maskY|marksY[ownY%10]
				over := isOver

				if ownY%10 < limit {
					over = 0
				} else if ownY%10 > limit {
					over = 1
				}

				place := (((ownX/10*y+ownY/10)*masks+nextX)*masks+nextY)*2 + over
				next[place] = (next[place] + count) % modulo
			}
		}

		ways = next
	}

	total := 0

	for maskX := range masks {
		for maskY := range masks {
			if maskX&maskY != 0 {
				total += ways[(maskX*masks+maskY)*2]
			}
		}
	}

	return total % modulo
}

func main() {
	digits := shared.ReadText()
	total := 0

	for _, digit := range digits {
		total = (total*10 + int(digit-'0')) % modulo
	}

	for y := 2; y <= 9; y++ {
		for x := 1; x < y; x++ {
			if common(x, y) == 1 {
				total = (total + 2*fractions(digits, x, y)) % modulo
			}
		}
	}

	fmt.Println(total)
}
