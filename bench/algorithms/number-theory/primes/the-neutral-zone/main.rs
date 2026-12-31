use shared::read_ints;

/// All the sums are taken modulo 2^32, so they are kept in u32.
fn sum_of_powers(count: u64, degree: u32) -> u32 {
    let line = count * (count + 1) / 2;

    match degree {
        0 => count as u32,
        1 => line as u32,
        2 if line % 3 == 0 => ((line / 3) as u32).wrapping_mul((2 * count + 1) as u32),
        2 => (line as u32).wrapping_mul(((2 * count + 1) / 3) as u32),
        _ => (line as u32).wrapping_mul(line as u32),
    }
}

struct Sieve {
    size: u64,
    middle: u64,
    primes: Vec<u64>,
    /// The different values of size / k, the largest one first.
    points: Vec<u64>,
}

impl Sieve {
    fn new(size: u64) -> Sieve {
        let middle = (1..).find(|value| value * value > size).unwrap() - 1;
        let mut is_composite = vec![false; middle as usize + 1];
        let mut primes = Vec::new();

        for number in 2..=middle {
            if !is_composite[number as usize] {
                primes.push(number);

                for other in (number * number..=middle).step_by(number as usize) {
                    is_composite[other as usize] = true;
                }
            }
        }

        let mut points = Vec::new();
        let mut value = size;

        while value > 0 {
            points.push(value);
            value = size / (size / value + 1);
        }

        Sieve { size, middle, primes, points }
    }

    fn place(&self, value: u64) -> usize {
        if value <= self.middle {
            self.points.len() - value as usize
        } else {
            (self.size / value) as usize - 1
        }
    }

    /// The sums of the powers of the primes up to each point.
    fn prime_sums(&self, degree: u32) -> Vec<u32> {
        let mut sums: Vec<u32> =
            self.points.iter().map(|point| sum_of_powers(*point, degree).wrapping_sub(1)).collect();
        for prime in &self.primes {
            let weight = (*prime as u32).wrapping_pow(degree);
            let before = if *prime > 2 { sums[self.place(prime - 1)] } else { 0 };

            for index in 0..self.points.len() {
                if self.points[index] < prime * prime {
                    break;
                }

                let rest = sums[self.place(self.points[index] / prime)].wrapping_sub(before);
                sums[index] = sums[index].wrapping_sub(weight.wrapping_mul(rest));
            }
        }

        sums
    }

    fn part(&self, degree: u32) -> u32 {
        let sums = self.prime_sums(degree);
        let mut part = 0u32;

        for prime in &self.primes {
            let mut count = 0;
            let mut left = self.size / prime;

            while left > 0 {
                count += left;
                left /= prime;
            }

            part = part.wrapping_add((*prime as u32).wrapping_pow(degree).wrapping_mul(count as u32));
        }

        for (index, point) in self.points.iter().enumerate() {
            if *point <= self.middle {
                break;
            }

            let lower = self.middle.max(self.points.get(index + 1).copied().unwrap_or(0));
            let own = sums[index].wrapping_sub(if lower > 1 { sums[self.place(lower)] } else { 0 });
            part = part.wrapping_add(own.wrapping_mul((self.size / point) as u32));
        }

        part
    }
}

fn main() {
    let numbers = read_ints();
    let sieve = Sieve::new(numbers[0] as u64);
    let mut total = 0u32;

    for degree in 0..4 {
        total = total.wrapping_add(sieve.part(degree).wrapping_mul(numbers[4 - degree as usize] as u32));
    }

    println!("{total}");
}
