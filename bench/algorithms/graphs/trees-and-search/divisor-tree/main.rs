use shared::{read_int, read_ints};

struct Tree {
    numbers: Vec<i64>,
    factors: Vec<i64>,
    primes: i64,
}

fn factors_in(number: i64) -> i64 {
    let mut rest = number;
    let mut count = 0;
    let mut factor = 2;

    while factor * factor <= rest {
        while rest % factor == 0 {
            rest /= factor;
            count += 1;
        }

        factor += 1;
    }

    count + (rest > 1) as i64
}

impl Tree {
    /// Puts each number under one of the larger ones or on the top; `left` is what is not used yet in each.
    fn smallest(&self, index: usize, left: &mut Vec<i64>, tops: i64, leaves: i64) -> i64 {
        if index == self.numbers.len() {
            return self.numbers.len() as i64 - self.primes + leaves + (tops > 1) as i64;
        }

        let number = self.numbers[index];
        left.push(number);
        let mut best = self.smallest(index + 1, left, tops + 1, leaves + self.factors[index]);

        for place in 0..index {
            if left[place] % number == 0 {
                left[place] /= number;
                best = best.min(self.smallest(index + 1, left, tops, leaves));
                left[place] *= number;
            }
        }

        left.pop();
        best
    }
}

fn main() {
    read_int();
    let mut numbers = read_ints();
    numbers.sort_by_key(|number| -number);
    let factors: Vec<i64> = numbers.iter().map(|number| factors_in(*number)).collect();
    let primes = factors.iter().filter(|count| **count == 1).count() as i64;
    println!("{}", Tree { numbers, factors, primes }.smallest(0, &mut vec![], 0, 0));
}
