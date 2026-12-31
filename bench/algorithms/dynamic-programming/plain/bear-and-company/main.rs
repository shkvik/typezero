use shared::{read_int, read_text};
use std::collections::HashMap;

struct Word {
    /// The places of the letters V, K and all the others.
    kinds: [Vec<usize>; 3],
    known: HashMap<([usize; 3], bool), usize>,
}

impl Word {
    /// The letters that a letter has to pass to come right after the used ones.
    fn moves_to(&self, used: [usize; 3], kind: usize) -> usize {
        let place = self.kinds[kind][used[kind]];
        let passed =
            |other: usize| self.kinds[other][used[other]..].iter().filter(|own| **own < place).count();
        (0..3).map(passed).sum()
    }

    fn cheapest(&mut self, used: [usize; 3], is_after_v: bool) -> usize {
        if (0..3).all(|kind| used[kind] == self.kinds[kind].len()) {
            return 0;
        }
        if let Some(ready) = self.known.get(&(used, is_after_v)) {
            return *ready;
        }

        let mut best = usize::MAX / 2;

        for kind in 0..3 {
            if used[kind] < self.kinds[kind].len() && !(kind == 1 && is_after_v) {
                let mut next = used;
                next[kind] += 1;
                best = best.min(self.moves_to(used, kind) + self.cheapest(next, kind == 0));
            }
        }

        self.known.insert((used, is_after_v), best);
        best
    }
}

fn main() {
    read_int();
    let mut word = Word { kinds: [Vec::new(), Vec::new(), Vec::new()], known: HashMap::new() };

    for (index, letter) in read_text().trim().chars().enumerate() {
        word.kinds["VK".find(letter).unwrap_or(2)].push(index);
    }

    println!("{}", word.cheapest([0; 3], false));
}
