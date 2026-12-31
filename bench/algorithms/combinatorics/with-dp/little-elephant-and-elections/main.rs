use shared::read_text;

const MODULO: i64 = 1_000_000_007;

/// The numbers up to the limit by the count of lucky digits.
struct Counting {
    digits: Vec<i64>,
    counts: [i64; 11],
}

impl Counting {
    fn collect(&mut self, place: usize, lucky: usize) {
        let rest = self.digits.len() - place;

        if rest == 0 {
            self.counts[lucky] += 1;

            return;
        }

        let limit = self.digits[place];

        for digit in 0..=limit {
            let now = lucky + (digit == 4 || digit == 7) as usize;

            if digit == limit {
                self.collect(place + 1, now);
                continue;
            }

            let mut ways = 1;

            for more in 0..rest {
                self.counts[now + more] += ways * 8i64.pow((rest - 1 - more) as u32);
                ways = ways * 2 * (rest - 1 - more) as i64 / (more as i64 + 1);
            }
        }
    }

    fn assign(&mut self, party: usize, left: usize) -> i64 {
        if party == 6 {
            return 1;
        }

        let mut total = 0;

        for lucky in 0..=left {
            let count = self.counts[lucky];

            if count > 0 {
                self.counts[lucky] -= 1;
                total += count % MODULO * self.assign(party + 1, left - lucky) % MODULO;
                self.counts[lucky] += 1;
            }
        }

        total % MODULO
    }
}

fn main() {
    let digits = read_text().trim().bytes().map(|digit| (digit - b'0') as i64).collect();
    let mut counting = Counting { digits, counts: [0; 11] };
    counting.collect(0, 0);
    counting.counts[0] -= 1;
    let mut answer = 0;

    for lucky in 1..=10 {
        answer = (answer + counting.counts[lucky] % MODULO * counting.assign(0, lucky - 1)) % MODULO;
    }

    println!("{answer}");
}
