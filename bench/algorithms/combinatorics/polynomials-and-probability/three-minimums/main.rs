use shared::{power, read_pair, read_text, Factorials, Series};

const MODULO: i64 = 998_244_353;

struct Solver {
    size: usize,
    limit: usize,
    /// The signs between the neighbours, from the first place on.
    signs: Vec<u8>,
    factorials: Factorials,
    shares: Vec<i64>,
}

impl Solver {
    fn is_free(&self, place: usize, sign: u8) -> bool {
        place < 1 || place > self.limit || self.signs[place] == sign
    }

    /// The orders of a part that begins at a place and has only one top, by the length.
    fn hills(&self, from: usize) -> Vec<i64> {
        let mut peak = from;

        while peak <= self.limit && self.signs[peak] == b'<' {
            peak += 1;
        }

        let mut end = peak;

        while end <= self.limit && self.signs[end] == b'>' {
            end += 1;
        }

        let rise = (peak - from) as i64;
        let mut counts = vec![1];
        let mut sum = 1;

        for place in from..=self.size {
            let steps = (place - from) as i64;

            if steps <= rise {
                counts.push(1);
            } else if peak > self.limit {
                sum = (2 * sum + self.factorials.choose(steps - 1, rise - 1)) % MODULO;
                counts.push(sum);
            } else if (place - 1).min(self.limit) >= end {
                counts.push(0);
            } else {
                counts.push(self.factorials.choose(steps, rise));
            }
        }

        counts
    }

    fn permutations(&self) -> i64 {
        let (size, limit, shares) = (self.size, self.limit, &self.shares);
        let inverse = |value: usize| power(value as i64, MODULO - 2, MODULO);
        let whole = (size + 2).next_power_of_two();
        let series = Series::new(2 * whole, MODULO);
        let mut both = vec![0, 1];
        let mut two = 1;

        for index in 1..size {
            both.push(two * shares[index + 1] % MODULO);
            two = two * 2 % MODULO;
        }

        let single = series.exponent(&both, whole);
        let least = limit + 1;
        let inner: Vec<Vec<i64>> = (0..=least).map(|place| self.hills(place + 1)).collect();
        let weight = |place: usize, length: usize| inner[place][length] * shares[length] % MODULO;
        let mut known = vec![0; least + 1];
        known[0] = 1;

        for last in 1..=least.min(size) {
            let mut sum = 0;

            for place in 1..=last {
                if self.is_free(place - 1, b'>') && (place == last || self.is_free(place, b'<')) {
                    sum = (sum + known[place - 1] * weight(place, last - place)) % MODULO;
                }
            }

            known[last] = sum * inverse(last) % MODULO;
        }

        let mut later = vec![0; size + 1];
        later[limit] = known[least] * least as i64 % MODULO;

        for place in 1..=least {
            if self.is_free(place - 1, b'>') && self.is_free(place, b'<') {
                for last in least + 1..=size {
                    later[last - 1] =
                        (later[last - 1] + known[place - 1] * weight(place, last - place)) % MODULO;
                }
            }
        }

        let ratio = series.product(&later, &series.inverse(&single, whole), whole);
        let mut grown = vec![0];

        for index in 1..=size {
            grown.push(ratio[index - 1] * inverse(index) % MODULO);
        }

        let mut left = series.product(&single, &grown, whole);
        left[..least].copy_from_slice(&known[..least]);
        let mut right = vec![0; size + 1];

        for place in limit..=size {
            right[place] = single[size - place];
        }

        for place in (1..limit).rev() {
            let mut sum = 0;

            for next in place + 1..=size {
                if (next == place + 1 || self.is_free(next - 1, b'>')) && self.is_free(next, b'<') {
                    sum = (sum + weight(place, next - place - 1) * right[next]) % MODULO;
                }
            }

            right[place] = sum * inverse(size - place) % MODULO;
        }

        let mut total = 0;

        for place in 1..=size {
            if self.is_free(place - 1, b'>') && (place == size || self.is_free(place, b'<')) {
                total = (total + left[place - 1] * right[place]) % MODULO;
            }
        }

        total * self.factorials.of(size as i64 - 1) % MODULO
    }
}

fn main() {
    let (size, limit) = read_pair();
    let signs = format!(" {}", read_text().trim()).into_bytes();
    let mut shares = vec![1];

    for index in 1..=size + 1 {
        shares.push(shares[index as usize - 1] * power(index, MODULO - 2, MODULO) % MODULO);
    }

    let factorials = Factorials::new(size + 1, MODULO);
    let solver = Solver { size: size as usize, limit: limit as usize, signs, factorials, shares };
    println!("{}", solver.permutations());
}
