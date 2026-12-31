use shared::read_ints;
use std::collections::VecDeque;

/// The smallest value among the last "width" ones.
struct Window {
    width: usize,
    values: VecDeque<(usize, i64)>,
}

impl Window {
    fn push(&mut self, place: usize, value: i64) -> i64 {
        while self.values.back().is_some_and(|last| last.1 >= value) {
            self.values.pop_back();
        }

        self.values.push_back((place, value));

        if self.values[0].0 + self.width <= place {
            self.values.pop_front();
        }

        self.values[0].1
    }
}

fn main() {
    let sizes = read_ints();
    let (rows, columns) = (sizes[0] as usize, sizes[1] as usize);
    let (height, width) = (sizes[2] as usize, sizes[3] as usize);
    let numbers = read_ints();
    let (mut value, x, y, z) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let wide = columns - width + 1;
    let mut least = vec![0; rows * wide];

    for row in 0..rows {
        let mut window = Window { width, values: VecDeque::new() };

        for column in 0..columns {
            let own = window.push(column, value);

            if column >= width - 1 {
                least[row * wide + column + 1 - width] = own;
            }

            value = (value * x + y) % z;
        }
    }

    let mut total = 0;

    for column in 0..wide {
        let mut window = Window { width: height, values: VecDeque::new() };

        for row in 0..rows {
            let own = window.push(row, least[row * wide + column]);

            if row >= height - 1 {
                total += own;
            }
        }
    }

    println!("{total}");
}
