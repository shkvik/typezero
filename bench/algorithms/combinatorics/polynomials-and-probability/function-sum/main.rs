use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

struct Counting {
    size: usize,
    limit: i64,
    factorials: Factorials,
}

impl Counting {
    fn powers(&self, value: i64) -> Vec<i64> {
        let near = value.rem_euclid(MODULO);
        let mut result = vec![1];

        for index in 0..self.size {
            result.push(result[index] * near % MODULO);
        }

        result
    }

    fn shares(&self, all: usize, taken: &[i64], left: &[i64]) -> Vec<i64> {
        (0..=all)
            .map(|count| {
                self.factorials.choose(all as i64, count as i64) * taken[count] % MODULO * left[all - count]
                    % MODULO
            })
            .collect()
    }

    /// The arrays where a place with the value is good, times the value.
    fn good(&self, value: i64) -> i64 {
        let less = self.powers(value - 1);
        let more = self.powers(self.limit - value);
        let most = self.powers(value);
        let least = self.powers(self.limit - value + 1);
        let mut total = 0;

        for place in 1..=self.size {
            let lower = self.shares(place - 1, &less, &least);
            let upper = self.shares(self.size - place, &more, &most);
            let mut before = 0;

            for (count, ways) in upper.iter().enumerate() {
                total = (total + before * ways) % MODULO;
                before = (before + lower.get(count).unwrap_or(&0)) % MODULO;
            }
        }

        total * value % MODULO
    }
}

fn main() {
    let (size, limit) = read_pair();
    let counting = Counting { size: size as usize, limit, factorials: Factorials::new(size, MODULO) };
    let mut sums = vec![0];

    for value in 1..=size + 2 {
        sums.push((sums[value as usize - 1] + counting.good(value)) % MODULO);
    }
    if limit < sums.len() as i64 {
        println!("{}", sums[limit as usize]);

        return;
    }

    // The sum is a polynomial of the limit, so its values in small places are enough.
    let mut result = 0;

    for index in 0..=size + 2 {
        let mut above = sums[index as usize];
        let mut below = 1;

        for other in (0..=size + 2).filter(|other| *other != index) {
            above = above * (limit - other) % MODULO;
            below = below * (index - other + MODULO) % MODULO;
        }

        result = (result + above * power(below, MODULO - 2, MODULO)) % MODULO;
    }

    println!("{result}");
}
