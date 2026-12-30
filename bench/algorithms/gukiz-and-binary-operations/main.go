package solution

func countArrays(length int, wanted int, bits int, modulo int) int {
	type Matrix [4]int

	multiply := func(first Matrix, second Matrix) Matrix {
		return Matrix{
			(first[0]*second[0] + first[1]*second[2]) % modulo,
			(first[0]*second[1] + first[1]*second[3]) % modulo,
			(first[2]*second[0] + first[3]*second[2]) % modulo,
			(first[2]*second[1] + first[3]*second[3]) % modulo,
		}
	}

	power := func(base Matrix) Matrix {
		result := Matrix{1, 0, 0, 1}
		square := base

		for left := length; left > 0; left /= 2 {
			if left%2 == 1 {
				result = multiply(result, square)
			}

			square = multiply(square, square)
		}

		return result
	}

	pairs := power(Matrix{1, 1, 1, 0})
	doubled := power(Matrix{2, 0, 0, 1})
	zeros := (pairs[0] + pairs[1]) % modulo
	ones := (doubled[0] - zeros + modulo) % modulo
	left := wanted
	result := 1 % modulo

	for bit := 0; bit < bits; bit++ {
		if left%2 == 1 {
			result = result * ones % modulo
		} else {
			result = result * zeros % modulo
		}

		left /= 2
	}

	if left > 0 {
		return 0
	}

	return result
}
