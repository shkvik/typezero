use shared::{read_int, read_pair, read_text};
use std::collections::VecDeque;

const BOMB: i64 = -1_000_000_000;

struct Thing {
    row: usize,
    column: usize,
    kind: usize,
}

fn main() {
    let (rows, columns) = read_pair();
    let (rows, columns) = (rows as usize, columns as usize);
    let field: Vec<Vec<u8>> = (0..rows).map(|_| read_text().into_bytes()).collect();
    let mut things = Vec::new();
    let mut start = (0, 0);

    for (row, line) in field.iter().enumerate() {
        for (column, letter) in line.iter().enumerate() {
            match letter {
                b'B' => things.push(Thing { row, column, kind: 0 }),
                b'1'..=b'8' => things.push(Thing { row, column, kind: (letter - b'0') as usize }),
                b'S' => start = (row, column),
                _ => {}
            }
        }
    }

    let mut prices = vec![BOMB];

    for _ in things.iter().filter(|thing| thing.kind > 0) {
        prices.push(read_int());
    }

    let masks = 1 << things.len();
    // Which things have a ray to the right that a step down from this cell crosses.
    let crossed = |row: usize, column: usize| {
        let own = |thing: &Thing| (thing.row == row && thing.column < column) as usize;
        things.iter().enumerate().fold(0, |mask, (index, thing)| mask | own(thing) << index)
    };

    let mut steps = vec![-1; rows * columns * masks];
    let first = (start.0 * columns + start.1) * masks;
    let mut queue = VecDeque::from([first]);
    steps[first] = 0;

    while let Some(state) = queue.pop_front() {
        let (place, mask) = (state / masks, state % masks);
        let (row, column) = (place / columns, place % columns);
        let near = [
            (row, column + 1),
            (row + 1, column),
            (row, column.wrapping_sub(1)),
            (row.wrapping_sub(1), column),
        ];

        for (next_row, next_column) in near {
            let letter = field.get(next_row).and_then(|line| line.get(next_column));

            if !matches!(letter, Some(b'.' | b'S')) {
                continue;
            }

            let change = if next_row == row { 0 } else { crossed(row.min(next_row), column) };
            let next = (next_row * columns + next_column) * masks + (mask ^ change);

            if steps[next] < 0 {
                steps[next] = steps[state] + 1;
                queue.push_back(next);
            }
        }
    }

    let mut best = 0;

    for mask in (0..masks).filter(|mask| steps[first + mask] >= 0) {
        let inside = things.iter().enumerate().filter(|(index, _)| mask >> index & 1 == 1);
        best = best.max(inside.map(|(_, thing)| prices[thing.kind]).sum::<i64>() - steps[first + mask]);
    }

    println!("{best}");
}
