package main

import (
	"fmt"
)

func main() {
	var xp, yp, xv, yv int
	fmt.Scan(&xp, &yp, &xv, &yv)

	if xp+yp <= max(xv, yv) || xp <= xv && yp <= yv {
		fmt.Println("Polycarp")
	} else {
		fmt.Println("Vasiliy")
	}
}
