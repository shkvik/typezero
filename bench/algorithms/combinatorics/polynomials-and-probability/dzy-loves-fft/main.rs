use shared::read_triple;
use std::fmt::Write;

struct Random {
    state: i64,
}

impl Random {
    fn index(&mut self, limit: usize) -> usize {
        self.state = (self.state * 37 + 10007) % 1_000_000_007;
        self.state as usize % limit
    }

    fn shuffle(&mut self, list: &mut [usize]) {
        for index in 0..list.len() {
            let other = self.index(index + 1);
            list.swap(index, other);
        }
    }
}

fn main() {
    let (size, ones, seed) = read_triple();
    let size = size as usize;
    let mut random = Random { state: seed };
    let mut a: Vec<usize> = (1..=size).collect();
    let mut b: Vec<usize> = (0..size).map(|index| (index < ones as usize) as usize).collect();
    random.shuffle(&mut a);
    random.shuffle(&mut b);
    let mut places = vec![0; size + 1];

    for (index, value) in a.iter().enumerate() {
        places[*value] = index;
    }

    let marked: Vec<usize> = (0..size).filter(|index| b[*index] == 1).collect();
    let mut answer = String::new();

    for index in 0..size {
        let is_good = |value: &usize| places[*value] <= index && b[index - places[*value]] == 1;
        // One of the largest numbers fits as a rule; if not, there are few ones to look through.
        let found = (1..=size).rev().take(40).find(is_good);
        let largest = found.unwrap_or_else(|| {
            marked
                .iter()
                .take_while(|place| **place <= index)
                .map(|place| a[index - place])
                .max()
                .unwrap_or(0)
        });

        writeln!(answer, "{largest}").unwrap();
    }

    print!("{answer}");
}
