use shared::{read_int, read_ints};

const MODULO: i64 = 998_244_353;

fn main() {
    let length = read_int() as usize;
    let limits: Vec<usize> = read_ints().iter().map(|limit| *limit as usize).collect();
    let width = length / 2 + 3;
    let cells = width * width;
    // The strings by the two last letters (0 is any other one) and the counts of the letters 1 and 2.
    let mut ways = vec![vec![0; cells]; 9];

    for first in 0..3 {
        for second in 0..3 {
            let count = |letter: usize| (first == letter) as usize + (second == letter) as usize;
            ways[first * 3 + second][count(1) * width + count(2)] += 24i64.pow(count(0) as u32);
        }
    }

    for size in 3..=length {
        let mut next = Vec::new();

        for state in 0..9 {
            let (middle, last) = (state / 3, state % 3);
            let shift = [0, width, 1][last];
            let mut row = vec![0; cells];

            for before in 0..3 {
                let factor = if before != last { [24, 1, 1][last] } else { [23, 0, 0][last] };
                let source = &ways[before * 3 + middle];

                if factor == 0 {
                    continue;
                }

                for x in 0..width.min(size + 1) {
                    for y in 0..width.min(size + 1 - x) {
                        let count = source[x * width + y];

                        if count > 0 && x * width + y + shift < cells {
                            row[x * width + y + shift] += count * factor;
                        }
                    }
                }
            }

            next.push(row.iter().map(|count| count % MODULO).collect());
        }

        ways = next;
    }

    // The sums over all the counts that are not less than the given ones.
    let mut sums = vec![0; cells];

    for x in (0..width).rev() {
        for y in (0..width).rev() {
            let sum: i64 = ways.iter().map(|row| row[x * width + y]).sum();
            let after = |right: usize, below: usize| {
                if y + right < width && x + below < width {
                    sums[(x + below) * width + y + right]
                } else {
                    0
                }
            };

            sums[x * width + y] = (sum + after(1, 0) + after(0, 1) - after(1, 1)).rem_euclid(MODULO);
        }
    }

    let above = |x: usize, y: usize| if x < width && y < width { sums[x * width + y] } else { 0 };
    let mut total = sums[0];

    for (index, limit) in limits.iter().enumerate() {
        total += MODULO - above(limit + 1, 0);

        for other in &limits[index + 1..] {
            total += above(limit + 1, other + 1);
        }
    }

    println!("{}", total % MODULO);
}
