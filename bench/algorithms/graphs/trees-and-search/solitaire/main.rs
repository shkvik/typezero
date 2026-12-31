use shared::{read_int, read_words};
use std::collections::HashSet;

struct Game {
    cards: Vec<String>,
    seen: HashSet<[usize; 4]>,
}

impl Game {
    fn fits(&self, first: usize, second: usize) -> bool {
        let (first, second) = (self.cards[first].as_bytes(), self.cards[second].as_bytes());
        first[0] == second[0] || first[1] == second[1]
    }

    /// Only the tops of the last three piles can differ from the cards that lay there.
    fn is_possible(&mut self, piles: usize, last: usize, middle: usize, third: usize) -> bool {
        if piles == 1 {
            return true;
        }
        if !self.seen.insert([piles, last, middle, third]) {
            return false;
        }

        let fourth = piles.saturating_sub(4);

        if self.fits(last, middle) && self.is_possible(piles - 1, last, third, fourth) {
            return true;
        }

        piles > 3 && self.fits(last, fourth) && self.is_possible(piles - 1, middle, third, last)
    }
}

fn main() {
    let count = read_int() as usize;
    let mut game = Game { cards: read_words(), seen: HashSet::new() };
    let is_possible = game.is_possible(count, count - 1, count.saturating_sub(2), count.saturating_sub(3));
    println!("{}", if is_possible { "YES" } else { "NO" });
}
