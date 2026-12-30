package solution

func maxTeams(experienced int, newbies int) int {
	byThree := (experienced + newbies) / 3

	return min(experienced, newbies, byThree)
}
