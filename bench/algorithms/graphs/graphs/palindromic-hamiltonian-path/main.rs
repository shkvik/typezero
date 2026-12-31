use shared::{read_pair, read_triple};
use std::collections::HashSet;

struct Search {
    near: Vec<usize>,
    letters: i64,
    /// The vertices that stand at the same distance from the ends of the path.
    pairs: Vec<(usize, usize)>,
    good: HashSet<u64>,
    total: i64,
}

impl Search {
    fn linked(&self, one: usize, other: usize) -> bool {
        self.near[one] >> other & 1 == 1
    }

    fn split(&mut self, free: usize) {
        if free == 0 {
            if self.is_walkable() {
                self.merge(0, 0, 0, 1);
            }

            return;
        }

        let left = free.trailing_zeros() as usize;

        for right in left + 1..self.near.len() {
            if free >> right & 1 == 1 {
                self.pairs.push((left, right));
                self.split(free ^ 1 << left ^ 1 << right);
                self.pairs.pop();
            }
        }
    }

    /// The pairs that can stand next to this one.
    fn links(&self, (left, right): (usize, usize)) -> usize {
        let mut result = 0;

        for (index, (first, second)) in self.pairs.iter().enumerate() {
            let straight = self.linked(left, *first) && self.linked(right, *second);
            let across = self.linked(left, *second) && self.linked(right, *first);

            if straight || across {
                result |= 1 << index;
            }
        }

        result
    }

    fn is_walkable(&self) -> bool {
        let links: Vec<usize> = self.pairs.iter().map(|pair| self.links(*pair)).collect();
        let all = 1 << links.len();
        let mut ends = vec![0; all];

        for (index, (left, right)) in self.pairs.iter().enumerate() {
            if self.linked(*left, *right) {
                ends[1 << index] = 1 << index;
            }
        }

        for mask in 1..all {
            let own = links.iter().enumerate().filter(|(index, _)| ends[mask] >> index & 1 == 1);
            let next = own.fold(0, |next, (_, link)| next | link) & !mask;

            for index in (0..links.len()).filter(|index| next >> index & 1 == 1) {
                ends[mask | 1 << index] |= 1 << index;
            }
        }

        ends[all - 1] != 0
    }

    /// Gives letters to the pairs: some of the known ones or a new one.
    fn merge(&mut self, pair: usize, classes: i64, code: u64, ways: i64) {
        if pair == self.pairs.len() {
            if self.good.insert(code) {
                self.total += ways;
            }

            return;
        }

        let (left, right) = self.pairs[pair];

        for kind in 0..=classes {
            let next = code | (kind as u64) << (3 * left) | (kind as u64) << (3 * right);

            if kind < classes {
                self.merge(pair + 1, classes, next, ways);
            } else if classes < self.letters {
                self.merge(pair + 1, classes + 1, next, ways * (self.letters - classes));
            }
        }
    }
}

fn main() {
    let (size, edges, letters) = read_triple();
    let mut near = vec![0; size as usize];

    for _ in 0..edges {
        let (from, to) = read_pair();
        near[from as usize - 1] |= 1 << (to - 1);
        near[to as usize - 1] |= 1 << (from - 1);
    }

    let mut search = Search { near, letters, pairs: vec![], good: HashSet::new(), total: 0 };
    search.split((1 << size) - 1);
    println!("{}", search.total);
}
