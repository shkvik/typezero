pub struct Solution;

impl Solution {
    pub fn min_tax(income: i64) -> i64 {
        let is_prime = |value: i64| {
            let mut divisor = 2;

            while divisor * divisor <= value {
                if value % divisor == 0 {
                    return false;
                }

                divisor += 1;
            }

            value > 1
        };

        if is_prime(income) {
            return 1;
        }
        if income % 2 == 0 || is_prime(income - 2) {
            return 2;
        }

        3
    }
}
