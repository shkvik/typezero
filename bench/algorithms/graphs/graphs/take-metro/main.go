package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type metro struct {
	stations, red int
}

func (m metro) ride(station, length int) int {
	step := length % m.stations

	if station < m.red {
		return (station + step) % m.stations
	}

	return (station - step + m.stations) % m.stations
}

func (m metro) last(station, left int) int {
	for ; left%m.stations != 0; left-- {
		station = m.ride(station, left)
	}

	// A block of rides starts at a station with a length that divides by the number of stations.
	seen := slices.Repeat([]int{-1}, m.stations)

	for blocks := left / m.stations; blocks > 0; blocks-- {
		if seen[station] >= 0 {
			blocks %= seen[station] - blocks

			if blocks == 0 {
				break
			}

			seen = slices.Repeat([]int{-1}, m.stations)
		}

		seen[station] = blocks

		for length := m.stations; length > 0; length-- {
			station = m.ride(station, length)
		}
	}

	return station
}

func main() {
	stations, red := shared.ReadPair()
	start, rides := shared.ReadPair()
	fmt.Println(metro{stations, red}.last(start-1, rides) + 1)
}
