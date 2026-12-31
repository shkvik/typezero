use shared::{read_ints, read_triple};
use std::collections::HashMap;

const WIDTH: usize = 27;

struct Search {
    cubes: Vec<i64>,
    stickers: usize,
    goal: i64,
    /// The ways of the first half by the sum and the number of stickers.
    counts: HashMap<i64, [i64; WIDTH]>,
}

impl Search {
    fn factorial(&self, value: i64) -> i64 {
        if value > 18 {
            self.goal + 1
        } else {
            (1..=value).product()
        }
    }

    fn collect(&mut self, index: usize, sum: i64, used: usize) {
        if sum > self.goal || used > self.stickers {
            return;
        }
        if index == self.cubes.len() / 2 {
            self.counts.entry(sum).or_insert([0; WIDTH])[used] += 1;

            return;
        }

        let own = self.cubes[index];
        self.collect(index + 1, sum, used);
        self.collect(index + 1, sum + own, used);
        self.collect(index + 1, sum + self.factorial(own), used + 1);
    }

    fn found(&self, index: usize, sum: i64, used: usize) -> i64 {
        if sum > self.goal || used > self.stickers {
            return 0;
        }
        if index == self.cubes.len() {
            return self.counts.get(&(self.goal - sum)).map_or(0, |ways| ways[self.stickers - used]);
        }

        let own = self.cubes[index];
        self.found(index + 1, sum, used)
            + self.found(index + 1, sum + own, used)
            + self.found(index + 1, sum + self.factorial(own), used + 1)
    }
}

fn main() {
    let (_, stickers, goal) = read_triple();
    let mut search = Search { cubes: read_ints(), stickers: stickers as usize, goal, counts: HashMap::new() };
    search.collect(0, 0, 0);

    for ways in search.counts.values_mut() {
        for used in 1..WIDTH {
            ways[used] += ways[used - 1];
        }
    }

    println!("{}", search.found(search.cubes.len() / 2, 0, 0));
}
