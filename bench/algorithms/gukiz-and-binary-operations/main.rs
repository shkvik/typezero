pub struct Solution;

impl Solution {
    pub fn count_arrays(length: i64, wanted: i64, bits: i64, modulo: i64) -> i64 {
        #[derive(Clone, Copy)]
        struct Matrix {
            a: i64,
            b: i64,
            c: i64,
            d: i64,
        }

        let multiply = |first: Matrix, second: Matrix| Matrix {
            a: (first.a * second.a + first.b * second.c) % modulo,
            b: (first.a * second.b + first.b * second.d) % modulo,
            c: (first.c * second.a + first.d * second.c) % modulo,
            d: (first.c * second.b + first.d * second.d) % modulo,
        };

        let power = |base: Matrix| {
            let mut result = Matrix {
                a: 1,
                b: 0,
                c: 0,
                d: 1,
            };
            let mut square = base;
            let mut left = length;

            while left > 0 {
                if left % 2 == 1 {
                    result = multiply(result, square);
                }

                square = multiply(square, square);
                left /= 2;
            }

            result
        };

        let pairs = power(Matrix {
            a: 1,
            b: 1,
            c: 1,
            d: 0,
        });
        let doubled = power(Matrix {
            a: 2,
            b: 0,
            c: 0,
            d: 1,
        });
        let zeros = (pairs.a + pairs.b) % modulo;
        let ones = (doubled.a - zeros + modulo) % modulo;
        let mut left = wanted;
        let mut result = 1 % modulo;

        for _ in 0..bits {
            result = result * if left % 2 == 1 { ones } else { zeros } % modulo;
            left /= 2;
        }

        if left > 0 {
            0
        } else {
            result
        }
    }
}
