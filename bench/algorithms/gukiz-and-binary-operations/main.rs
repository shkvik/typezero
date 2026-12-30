pub struct Solution;

impl Solution {
    pub fn count_arrays(length: i64, wanted: i64, bits: i64, modulo: i64) -> i64 {
        let multiply = |first: [i64; 4], second: [i64; 4]| {
            [
                (first[0] * second[0] + first[1] * second[2]) % modulo,
                (first[0] * second[1] + first[1] * second[3]) % modulo,
                (first[2] * second[0] + first[3] * second[2]) % modulo,
                (first[2] * second[1] + first[3] * second[3]) % modulo,
            ]
        };

        let power = |base: [i64; 4]| {
            let mut result = [1, 0, 0, 1];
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

        let pairs = power([1, 1, 1, 0]);
        let doubled = power([2, 0, 0, 1]);
        let zeros = (pairs[0] + pairs[1]) % modulo;
        let ones = (doubled[0] - zeros + modulo) % modulo;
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
