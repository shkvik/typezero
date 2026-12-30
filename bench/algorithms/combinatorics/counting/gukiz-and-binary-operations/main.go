package solution

func countArrays(length int, wanted int, bits int, modulo int) int {
	type Matrix struct{ a, b, c, d int }

	multiply := func(first Matrix, second Matrix) Matrix {
		return Matrix{
			a: (first.a*second.a + first.b*second.c) % modulo,
			b: (first.a*second.b + first.b*second.d) % modulo,
			c: (first.c*second.a + first.d*second.c) % modulo,
			d: (first.c*second.b + first.d*second.d) % modulo,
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
	zeros := (pairs.a + pairs.b) % modulo
	ones := (doubled.a - zeros + modulo) % modulo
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
