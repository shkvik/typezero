package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	price, money, bananas := shared.ReadTriple()
	fmt.Println(max(0, price*bananas*(bananas+1)/2-money))
}
