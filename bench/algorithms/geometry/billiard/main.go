package main

import (
	"fmt"
)

// bezout gives the greatest common divisor with the factors that give it.
func bezout(a, b int) (int, int, int) {
	if b == 0 {
		return a, 1, 0
	}

	divisor, x, y := bezout(b, a%b)

	return divisor, y, x - a/b*y
}

// pocket gives the place where a ball that goes up and to the right comes, if there is one.
func pocket(n, m, x, y int) (int, int, bool) {
	divisor, inverse, _ := bezout(n, m)

	if (x-y)%divisor != 0 {
		return 0, 0, false
	}

	cycle := m / divisor
	shift := ((x-y)/divisor%cycle + cycle) % cycle
	turns := (inverse%cycle + cycle) % cycle * shift % cycle

	if turns*n <= x {
		turns += cycle
	}

	sides := (turns*n - x + y) / m

	return turns % 2 * n, sides % 2 * m, true
}

func turned(isForward bool, size, place int) int {
	if isForward {
		return place
	}

	return size - place
}

func main() {
	var n, m, x, y, dx, dy int
	fmt.Scan(&n, &m, &x, &y, &dx, &dy)
	isRight, isUp := dx > 0, dy > 0

	switch {
	case dx == 0 && (x == 0 || x == n):
		fmt.Println(x, turned(isUp, m, m))

		return
	case dy == 0 && (y == 0 || y == m):
		fmt.Println(turned(isRight, n, n), y)

		return
	case dx != 0 && dy != 0:
		endX, endY, isFound := pocket(n, m, turned(isRight, n, x), turned(isUp, m, y))

		if isFound {
			fmt.Println(turned(isRight, n, endX), turned(isUp, m, endY))

			return
		}
	}

	fmt.Println(-1)
}
