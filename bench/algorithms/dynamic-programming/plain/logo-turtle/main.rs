use shared::{read_int, read_text};
use std::collections::HashMap;

struct Turtle {
    commands: Vec<u8>,
    known: HashMap<(usize, i64, i64), i64>,
}

impl Turtle {
    fn farthest(&mut self, index: usize, left: i64, direction: i64) -> i64 {
        if left < 0 || index == self.commands.len() {
            return if left >= 0 && left % 2 == 0 { 0 } else { -1000 };
        }
        if let Some(saved) = self.known.get(&(index, left, direction)) {
            return *saved;
        }

        let (walked, turned) = if self.commands[index] == b'F' { (left, left - 1) } else { (left - 1, left) };
        let walk = direction + self.farthest(index + 1, walked, direction);
        let best = walk.max(self.farthest(index + 1, turned, -direction));
        self.known.insert((index, left, direction), best);
        best
    }
}

fn main() {
    let commands = read_text().trim().as_bytes().to_vec();
    let changes = read_int();
    let mut turtle = Turtle { commands, known: HashMap::new() };
    println!("{}", turtle.farthest(0, changes, 1).max(turtle.farthest(0, changes, -1)));
}
