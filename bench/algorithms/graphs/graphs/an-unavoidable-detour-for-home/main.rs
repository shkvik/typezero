use shared::{read_int, read_ints, Factorials};
use std::collections::HashMap;

const MODULO: i64 = 1_000_000_007;

struct Layers {
    factorials: Factorials,
    known: HashMap<(i64, i64, i64), i64>,
}

impl Layers {
    /// The ways to link new towns with a layer where so many towns have one and two free ends.
    fn ways(&mut self, news: i64, ones: i64, twos: i64) -> i64 {
        if news < 0 || ones < 0 || twos < 0 {
            return 0;
        }
        if news + ones + twos == 0 {
            return 1;
        }
        if let Some(ready) = self.known.get(&(news, ones, twos)) {
            return *ready;
        }

        let mut ways = 0;

        if news > 0 {
            ways += ones * self.ways(news - 1, ones - 1, twos);
            ways += twos * self.ways(news - 1, ones + 1, twos - 1);
        } else if ones > 0 {
            for inner in 0..=twos {
                let rest = self.ways(0, ones - 2, twos - inner);
                ways = (ways + self.factorials.arrange(twos, inner) * rest % MODULO * (ones - 1)) % MODULO;
            }
        } else {
            for others in 2..twos {
                let rings = self.factorials.arrange(twos - 1, others) * ((MODULO + 1) / 2) % MODULO;
                ways = (ways + rings * self.ways(0, 0, twos - 1 - others)) % MODULO;
            }
        }

        ways %= MODULO;
        self.known.insert((news, ones, twos), ways);
        ways
    }
}

fn main() {
    let towns = read_int();
    let mut sums = vec![0];

    for degree in read_ints() {
        sums.push(sums[sums.len() - 1] + degree - 2);
    }

    let mut layers = Layers { factorials: Factorials::new(towns, MODULO), known: HashMap::new() };
    let size = towns as usize + 1;
    let mut ways = vec![vec![0; size]; size];
    let first = sums[1] + 2;

    if first < towns {
        ways[first as usize + 1][first as usize] = 1;
    }

    let mut answer = 0;

    for done in first + 1..=towns {
        for last in 1..done {
            let count = ways[done as usize][last as usize];

            if count == 0 {
                continue;
            }

            let twos = sums[done as usize] - sums[(done - last) as usize];

            if done == towns {
                answer = (answer + count * layers.ways(0, last - twos, twos)) % MODULO;
            }

            for news in 1..=towns - done {
                let cell = &mut ways[(done + news) as usize][news as usize];
                *cell = (*cell + count * layers.ways(news, last - twos, twos)) % MODULO;
            }
        }
    }

    println!("{answer}");
}
