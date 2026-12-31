package main

import (
	"algorithms/shared"
	"fmt"
)

func canKeep(water, room, days, used, added int) bool {
	if used > added {
		if water+added > room {
			water -= used
			days--
		}

		return water >= 0 && water/(used-added) >= days
	}

	seen := make([]bool, used)

	for {
		days -= water / used
		water %= used

		if days <= 0 || seen[water] {
			return true
		}
		if water+added > room {
			return false
		}

		seen[water] = true
		water += added
	}
}

func main() {
	limits := shared.ReadInts()
	low := limits[1]

	if canKeep(limits[0]-low, limits[2]-low, limits[3], limits[4], limits[5]) {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
