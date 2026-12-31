use shared::{power, read_ints};

struct Source(i64);

impl Source {
    fn next(&mut self, limit: i64) -> i64 {
        let value = self.0;
        self.0 = (value * 7 + 13) % 1_000_000_007;
        value % limit
    }
}

/// Parts of equal values; the last one has the end of the row.
struct Talismans {
    parts: Vec<(i64, i64)>,
}

impl Talismans {
    fn split(&mut self, place: i64) -> usize {
        let after = self.parts.partition_point(|part| part.0 <= place);
        let (from, value) = self.parts[after - 1];

        if from == place {
            return after - 1;
        }

        self.parts.insert(after, (place, value));
        after
    }

    fn length_of(&self, index: usize) -> i64 {
        self.parts[index + 1].0 - self.parts[index].0
    }

    fn smallest(&self, from: usize, to: usize, rank: i64) -> i64 {
        let mut found: Vec<(i64, i64)> =
            (from..to).map(|index| (self.parts[index].1, self.length_of(index))).collect();
        found.sort();
        let mut left = rank;

        for (value, length) in found {
            left -= length;

            if left <= 0 {
                return value;
            }
        }

        0
    }

    fn sum(&self, from: usize, to: usize, exponent: i64, modulo: i64) -> i64 {
        (from..to).fold(0, |total, index| {
            let own = power(self.parts[index].1 % modulo, exponent, modulo);
            (total + own * self.length_of(index)) % modulo
        })
    }
}

fn main() {
    let numbers = read_ints();
    let (size, operations, most) = (numbers[0], numbers[1], numbers[3]);
    let mut source = Source(numbers[2]);
    let mut parts: Vec<(i64, i64)> = (1..=size).map(|place| (place, source.next(most) + 1)).collect();
    parts.push((size + 1, 0));
    let mut talismans = Talismans { parts };

    for _ in 0..operations {
        let kind = source.next(4) + 1;
        let one = source.next(size) + 1;
        let other = source.next(size) + 1;
        let (left, right) = (one.min(other), one.max(other));
        let x = source.next(if kind == 3 { right - left + 1 } else { most }) + 1;
        let y = if kind == 4 { source.next(most) + 1 } else { 1 };
        let from = talismans.split(left);
        let to = talismans.split(right + 1);

        match kind {
            1 => talismans.parts[from..to].iter_mut().for_each(|part| part.1 += x),
            2 => drop(talismans.parts.splice(from..to, [(left, x)])),
            3 => println!("{}", talismans.smallest(from, to, x)),
            _ => println!("{}", talismans.sum(from, to, x, y)),
        }
    }
}
