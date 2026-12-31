use shared::{read_pair, Factorials, Series};

const MODULO: i64 = 998_244_353;
const LEAF: usize = 32;

/// What a block of places does with the numbers that come from the blocks after it.
struct Block {
    factor: Vec<i64>,
    outer: Vec<i64>,
    slope: Vec<i64>,
    sum: Vec<i64>,
    known: Vec<i64>,
}

struct Solver {
    degree: usize,
    size: usize,
    series: Series,
    factorials: Factorials,
    inverses: Vec<i64>,
}

fn stepped(list: &[i64], place: i64, share: i64) -> Vec<i64> {
    let mut result = vec![0; list.len() + 1];
    let still = place * share % MODULO;

    for (index, value) in list.iter().enumerate() {
        result[index] = (result[index] + MODULO - value * still % MODULO) % MODULO;
        result[index + 1] = (result[index + 1] + MODULO - value * share % MODULO) % MODULO;
    }

    result
}

impl Solver {
    fn weights(&self) -> Vec<i64> {
        let sign = |index: usize| if index % 2 == 0 { 1 } else { MODULO - 1 };
        let log: Vec<i64> =
            (0..self.size).map(|index| self.inverses[index + 1] * sign(index) % MODULO).collect();
        let mut last = 0;
        let powers = self.series.power(&log, -(self.degree as i64) - 1, self.size);
        powers
            .iter()
            .map(|value| {
                last = (value - last + MODULO) % MODULO;
                last
            })
            .collect()
    }

    fn leaf(&self, from: usize, length: usize, weight: &[i64]) -> Block {
        let mut factor = vec![1];
        let mut outer = vec![0];
        let mut slope = vec![0];
        let mut sum = vec![0];
        let mut known: Vec<i64> = Vec::new();

        for done in 0..length {
            let place = from + length - 1 - done;
            let share = self.inverses[place + 1];
            let own = if place <= self.degree { weight[self.degree - place] } else { 0 };
            factor = stepped(&factor, place as i64, share);
            outer = stepped(&outer, place as i64, share);
            slope = stepped(&slope, place as i64, share);
            sum = stepped(&sum, place as i64, share);
            outer[done + 1] += done as i64 + 2;
            slope[done + 1] += 1;
            sum[0] += own;

            for (index, value) in known.iter().enumerate() {
                sum[index + 1] = (sum[index + 1] + (index as i64 + 2) * value) % MODULO;
            }

            known.insert(0, own);
        }

        Block { factor, outer, slope, sum, known }
    }

    fn joined(&self, first: Block, second: Block, half: usize) -> Block {
        let whole = 2 * half;
        let spectrum = |list: &[i64]| self.series.spectrum(list, whole);
        let factor_spectrum = spectrum(&first.factor);
        let turned: Vec<i64> =
            (0..).zip(&second.known).map(|(index, value)| value * index % MODULO).collect();
        let mut factor = self.series.joined(&factor_spectrum, &spectrum(&second.factor));
        let mut outer = self.series.joined(&factor_spectrum, &spectrum(&second.outer));
        let mut slope = self.series.joined(&factor_spectrum, &spectrum(&second.slope));
        let straight = self.series.joined(&factor_spectrum, &spectrum(&second.sum));
        let inner = self.series.joined(&spectrum(&first.outer), &spectrum(&second.known));
        let last = self.series.joined(&spectrum(&first.slope), &spectrum(&turned));
        let mut sum = self.series.sum(&self.series.sum(&straight, &inner), &last);
        self.series.restore(&mut factor);
        self.series.restore(&mut outer);
        self.series.restore(&mut slope);
        self.series.restore(&mut sum);
        // The highest coefficient of each product came to the place of the lowest one.
        let top = first.factor[half] * second.factor[half] % MODULO;
        factor[0] = (factor[0] - top + MODULO) % MODULO;
        factor.push(top);
        outer.push(outer[0]);
        slope.push(slope[0]);
        outer[0] = 0;
        slope[0] = 0;

        for index in 1..=half {
            let share = first.slope[index];
            let own = first.outer[index] + half as i64 * share;
            outer[index + half] = (outer[index + half] + own) % MODULO;
            slope[index + half] = (slope[index + half] + share) % MODULO;
        }

        for index in 0..half {
            sum[index] = (sum[index] + first.sum[index]) % MODULO;
        }

        let mut known = first.known;
        known.extend(second.known);
        Block { factor, outer, slope, sum, known }
    }

    fn block(&self, from: usize, length: usize, weight: &[i64]) -> Block {
        if length <= LEAF {
            return self.leaf(from, length, weight);
        }

        let half = length / 2;
        self.joined(self.block(from, half, weight), self.block(from + half, half, weight), half)
    }

    fn plain(&self) -> Vec<i64> {
        let parts = self.block(0, self.size, &self.weights()).sum;
        let factorial = |index: usize| self.factorials.of(index as i64);
        let mut left = Vec::new();
        let mut right = Vec::new();
        let mut shares = Vec::new();
        let mut share = 1;

        for index in 0..=self.degree {
            if index > 0 {
                share = share * self.inverses[index] % MODULO;
            }

            let own = parts[index] * factorial(self.degree - index) % MODULO;
            left.push(own * factorial(self.degree) % MODULO);
            right.push(if index % 2 == 0 { share } else { MODULO - share });
            shares.push(share);
        }

        let shifted = self.series.product(&left, &right, self.size);
        (0..=self.degree).map(|index| shifted[self.degree - index] * shares[index] % MODULO).collect()
    }
}

fn main() {
    let (count, joins) = read_pair();
    let degree = (count - joins - 1) as usize;
    let size = (degree + 1).next_power_of_two();
    let mut inverses = vec![0, 1];

    for index in 2..=size as i64 {
        inverses.push((MODULO - MODULO / index) * inverses[(MODULO % index) as usize] % MODULO);
    }

    let series = Series::new(2 * size, MODULO);
    let factorials = Factorials::new(count.max(size as i64), MODULO);
    let ways = factorials.choose(count - 1, joins);
    let solver = Solver { degree, size, series, factorials, inverses };
    let mut answers = vec!["0".to_string(); joins as usize];
    answers.extend(solver.plain().iter().map(|value| (value * ways % MODULO).to_string()));
    println!("{}", answers.join(" "));
}
