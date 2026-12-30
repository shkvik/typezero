package solution

func findLetters(questions [][]int) string {
	const zero = "What are you doing at the end of the world? Are you busy? Will you save us?"
	const head = "What are you doing while sending \""
	const middle = "\"? Are you busy? Will you send \""
	const tail = "\"?"
	const most = 1000000000000000000

	lengths := []int{len(zero)}
	answer := []byte{}

	for length := len(zero); length < most; {
		length = length*2 + len(head) + len(middle) + len(tail)
		lengths = append(lengths, length)
	}

	lengthOf := func(level int) int {
		if level < len(lengths) {
			return lengths[level]
		}

		return most
	}

	for _, question := range questions {
		level, at := question[0], question[1]-1
		letter := byte(0)

		if at >= lengthOf(level) {
			letter = '.'
		}

		for letter == 0 {
			if level == 0 {
				letter = zero[at]
				break
			}
			if at < len(head) {
				letter = head[at]
				break
			}

			level--
			at -= len(head)

			inner := lengthOf(level)
			if at < inner {
				continue
			}

			at -= inner

			if at < len(middle) {
				letter = middle[at]
				break
			}

			at -= len(middle)

			if at >= inner {
				letter = tail[at-inner]
			}
		}

		answer = append(answer, letter)
	}

	return string(answer)
}
