use shared::read_pair;

/// What is on the bank of a state besides the wolves: all the goats, as many goats as wolves, no goats.
const FULL: i64 = 0;
const SAME: i64 = 1;
const NONE: i64 = 2;

struct Banks {
    animals: i64,
    width: i64,
    steps: Vec<i64>,
    next: Vec<usize>,
    queue: Vec<i64>,
}

impl Banks {
    /// The first place from the given one on that is not visited yet.
    fn free(&mut self, place: usize) -> usize {
        let mut root = place;

        while self.next[root] != root {
            root = self.next[root];
        }

        let mut own = place;

        while own != root {
            own = std::mem::replace(&mut self.next[own], root);
        }

        root
    }

    fn visit(&mut self, place: i64, count: i64) {
        let index = place as usize;

        if self.steps[index] == -1 {
            self.steps[index] = count;
            self.next[index] = index + 1;
            self.queue.push(place);
        }
    }

    /// Visits the other bank when from "low" to "high" wolves stay here.
    fn reach(&mut self, side: i64, kind: i64, low: i64, high: i64, count: i64) {
        let to = self.animals.min(self.animals - low);
        let other = (1 - side) * 3;
        let start = (other + 2 - kind) * self.width;
        let mut wolves = (self.animals - high).max(0);

        while wolves <= to {
            wolves = self.free((start + wolves) as usize) as i64 - start;

            if wolves > to {
                break;
            }

            self.visit(start + wolves, count);

            if kind == SAME && wolves == self.animals {
                self.visit((other + FULL) * self.width + wolves, count);
            }
            if kind == SAME && wolves == 0 {
                self.visit((other + NONE) * self.width, count);
            }
        }
    }
}

fn main() {
    let (animals, room) = read_pair();
    let width = animals + 2;
    let size = 6 * width as usize;
    let mut banks =
        Banks { animals, width, steps: vec![-1; size], next: (0..size).collect(), queue: Vec::new() };
    banks.visit(animals, 0);
    banks.visit(width + animals, 0);
    let mut head = 0;

    while head < banks.queue.len() {
        let state = banks.queue[head];
        let count = banks.steps[state as usize] + 1;
        let kind = state / width % 3;
        let side = state / width / 3;
        let wolves = state % width;
        head += 1;

        if kind == FULL {
            banks.reach(side, FULL, (wolves - room).max(0), wolves - 1, count);
            let low = ((animals + wolves - room + 1) / 2).max(0);
            banks.reach(side, SAME, low, wolves.min(animals - 1), count);

            if animals <= room {
                banks.reach(side, NONE, (wolves - (room - animals)).max(0), wolves, count);
            }
        } else if kind == SAME {
            banks.reach(side, SAME, (wolves - room / 2).max(0), wolves - 1, count);

            if wolves > 0 {
                banks.reach(side, NONE, (2 * wolves - room).max(0), wolves, count);
            }
        } else {
            banks.reach(side, NONE, (wolves - room).max(0), wolves - 1, count);
        }
    }

    let ends = [FULL, SAME].map(|kind| banks.steps[((3 + kind) * width + animals) as usize]);
    println!("{}", ends.iter().filter(|count| **count >= 0).min().unwrap_or(&-1));
}
