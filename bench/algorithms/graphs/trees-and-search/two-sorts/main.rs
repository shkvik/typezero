use shared::read_int;

const INNER: i64 = 998_244_353;
const OUTER: i64 = 1_000_000_007;
const BLOCK: i64 = 1_000_000;

/// Numbers of one length: how many digits the longest numbers that stand before them have.
struct Range {
    tens: Vec<i64>,
    length: usize,
    most: usize,
    base: i64,
}

impl Range {
    /// The place in the order of texts without the value, up to a constant.
    fn slope(&self, value: i64) -> i64 {
        let mut sum = -value;
        let mut rest = value;

        for _ in 0..self.length {
            sum += rest;
            rest /= 10;
        }

        for other in self.length + 1..=self.most {
            sum += value * self.tens[other - self.length];
        }

        sum
    }

    fn direct(&self, from: i64, to: i64) -> i64 {
        (from..=to).map(|value| (self.slope(value) + self.base).rem_euclid(INNER)).sum::<i64>() % OUTER
    }

    fn sum(&self, from: i64, to: i64) -> i64 {
        let first = (from + BLOCK - 1) / BLOCK;
        let end = (to + 1) / BLOCK;

        if first >= end {
            return self.direct(from, to);
        }

        let mut inner: Vec<i64> = (0..BLOCK).map(|value| self.slope(value).rem_euclid(INNER)).collect();
        inner.sort_unstable();
        let all = inner.iter().sum::<i64>() % OUTER;
        let mut total = self.direct(from, first * BLOCK - 1) + self.direct(end * BLOCK, to);

        for block in first..end {
            let own = (self.slope(block * BLOCK) + self.base).rem_euclid(INNER);
            let over = BLOCK - inner.partition_point(|value| *value < INNER - own) as i64;
            total = (total + own * BLOCK + all - over * INNER % OUTER) % OUTER;
        }

        total
    }
}

fn main() {
    let last = read_int();
    let digits = last.to_string().len();
    let tens: Vec<i64> = (0..14).map(|exponent| 10i64.pow(exponent)).collect();
    let ones: i64 = tens[..digits].iter().sum();
    let mut total = 0;

    for length in 1..=digits {
        let from = tens[length - 1];
        let to = last.min(tens[length] - 1);
        let base = length as i64 - ones;
        let low = Range { tens: tens.clone(), length, most: digits, base };

        if length == digits {
            total += low.sum(from, to);
            continue;
        }

        let middle = (last + 1) / tens[digits - length];
        let high = Range { tens: tens.clone(), length, most: digits - 1, base: base + last + 1 };
        total += low.sum(from, to.min(middle)) + high.sum(from.max(middle + 1), to);
    }

    println!("{}", total.rem_euclid(OUTER));
}
