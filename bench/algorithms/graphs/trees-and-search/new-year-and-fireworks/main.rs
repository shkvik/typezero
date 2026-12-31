use shared::{read_int, read_ints};
use std::collections::HashSet;

const STEPS: [(i64, i64); 8] = [(0, 1), (1, 1), (1, 0), (1, -1), (0, -1), (-1, -1), (-1, 0), (-1, 1)];

fn main() {
    read_int();
    let mut visited = HashSet::new();
    // The parts of one level: where they start and their directions.
    let mut parts = HashSet::from([(0, 0, 0)]);

    for time in read_ints() {
        let mut next = HashSet::new();

        for (x, y, direction) in parts {
            let (step_x, step_y) = STEPS[direction];

            for cell in 0..time {
                visited.insert((x + cell * step_x, y + cell * step_y));
            }

            let (last_x, last_y) = (x + (time - 1) * step_x, y + (time - 1) * step_y);

            for turned in [(direction + 1) % 8, (direction + 7) % 8] {
                next.insert((last_x + STEPS[turned].0, last_y + STEPS[turned].1, turned));
            }
        }

        parts = next;
    }

    println!("{}", visited.len());
}
