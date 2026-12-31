use shared::read_pair;
use std::collections::VecDeque;

const NEVER: i64 = 1_000_000_000;

/// The smallest value among those pushed for the last "width" places.
struct Window {
    width: i64,
    values: VecDeque<(i64, i64)>,
}

impl Window {
    fn new(width: i64) -> Window {
        Window { width, values: VecDeque::new() }
    }

    fn push(&mut self, place: i64, value: i64) {
        while self.values.back().is_some_and(|last| last.1 >= value) {
            self.values.pop_back();
        }

        self.values.push_back((place, value));

        while self.values[0].0 < place - self.width {
            self.values.pop_front();
        }
    }

    fn smallest(&self) -> i64 {
        self.values[0].1
    }
}

fn main() {
    let (size, periods) = read_pair();
    let mut best = vec![NEVER; size as usize + 1];
    best[0] = 0;

    for _ in 0..periods {
        let (from, to) = read_pair();
        let mut next = best.clone();
        let mut twice = Window::new(to - from);
        let mut once = Window::new(to - from);

        for place in 0..=size.min(to) {
            twice.push(place, best[place as usize]);
            next[place as usize] = next[place as usize].min(twice.smallest() + 2);
        }

        for place in (0..=to).rev() {
            let other = to - place;
            once.push(other, if other <= size { best[other as usize] } else { NEVER });

            if place <= size {
                next[place as usize] = next[place as usize].min(once.smallest() + 1);
            }
        }

        best = next;
    }

    let flips = best[size as usize];

    if flips >= NEVER {
        println!("Hungry");
    } else {
        println!("Full\n{flips}");
    }
}
