package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

var small = strings.Fields(`zero one two three four five six seven eight nine ten eleven twelve
thirteen fourteen fifteen sixteen seventeen eighteen nineteen`)
var tens = strings.Fields("twenty thirty forty fifty sixty seventy eighty ninety")

func main() {
	score := shared.ReadInt()

	if score < 20 {
		fmt.Println(small[score])
	} else if score%10 == 0 {
		fmt.Println(tens[score/10-2])
	} else {
		fmt.Println(tens[score/10-2] + "-" + small[score%10])
	}
}
