use shared::{read_ints, read_pair};
use std::collections::HashMap;

struct Game {
    limit: i64,
    vectors: Vec<(i64, i64)>,
    known: HashMap<(i64, i64), bool>,
}

impl Game {
    fn is_won(&mut self, x: i64, y: i64) -> bool {
        if x * x + y * y > self.limit * self.limit {
            return true;
        }
        if let Some(saved) = self.known.get(&(x, y)) {
            return *saved;
        }

        let result = (0..self.vectors.len())
            .any(|index| !self.is_won(x + self.vectors[index].0, y + self.vectors[index].1));
        self.known.insert((x, y), result);
        result
    }
}

fn main() {
    let numbers = read_ints();
    let vectors = (0..numbers[2]).map(|_| read_pair()).collect();
    let mut game = Game { limit: numbers[3], vectors, known: HashMap::new() };
    println!("{}", if game.is_won(numbers[0], numbers[1]) { "Anton" } else { "Dasha" });
}
