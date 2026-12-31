use shared::{read_int, read_text};
use std::collections::{BTreeMap, HashMap};

struct Game {
    /// For each diagonal and each letter the set of rows where the letter stands.
    letters: Vec<BTreeMap<u8, usize>>,
    known: HashMap<(usize, usize), i64>,
}

fn value_of(letter: u8) -> i64 {
    match letter {
        b'a' => 1,
        b'b' => -1,
        _ => 0,
    }
}

impl Game {
    /// The best score that is still to come, if the word can end now in any of the rows.
    fn best(&mut self, diagonal: usize, mask: usize) -> i64 {
        if diagonal + 1 == self.letters.len() {
            return 0;
        }
        if let Some(known) = self.known.get(&(diagonal, mask)) {
            return *known;
        }

        let reach = mask | mask << 1;
        let mut scores = Vec::new();

        for (letter, places) in self.letters[diagonal + 1].clone() {
            if places & reach != 0 {
                scores.push(value_of(letter) + self.best(diagonal + 1, places & reach));
            }
        }

        let best = if diagonal % 2 == 1 { scores.iter().max() } else { scores.iter().min() };
        self.known.insert((diagonal, mask), *best.unwrap());
        *best.unwrap()
    }
}

fn main() {
    let size = read_int() as usize;
    let mut letters: Vec<BTreeMap<u8, usize>> = vec![BTreeMap::new(); 2 * size - 1];

    for row in 0..size {
        for (column, letter) in read_text().trim().bytes().enumerate() {
            *letters[row + column].entry(letter).or_insert(0) |= 1 << row;
        }
    }

    let first = value_of(*letters[0].keys().next().unwrap());
    let score = first + Game { letters, known: HashMap::new() }.best(0, 1);
    println!("{}", ["SECOND", "DRAW", "FIRST"][(score.signum() + 1) as usize]);
}
