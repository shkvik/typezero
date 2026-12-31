use shared::read_ints;

fn main() {
    let limits = read_ints();
    let [size, depth, wanted, modulo] = limits[..] else { return };
    let (size, wanted) = (size as usize, wanted as usize);
    let width = size / 2 + 2;

    if wanted >= width {
        println!("0");

        return;
    }

    let mut choose = vec![vec![0; size + 1]; size + 1];

    for row in 0..=size {
        choose[row][0] = 1 % modulo;

        for taken in 1..=row {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
        }
    }

    // The orders of so many numbers, by the numbers on the level.
    let mut ways = vec![vec![0; width]; size + 1];
    let mut factorial = 1 % modulo;
    ways[0][0] = factorial;

    for (length, row) in ways.iter_mut().enumerate().skip(1) {
        factorial = factorial * length as i64 % modulo;
        row[1] = factorial;
    }

    for _ in 2..=depth {
        let mut next = vec![vec![0; width]; size + 1];
        next[0][0] = 1 % modulo;

        for length in 1..=size {
            for left in 0..length {
                let right = length - 1 - left;

                for some in 0..=left.div_ceil(2) {
                    let first = ways[left][some] * choose[length - 1][left] % modulo;

                    if first == 0 {
                        continue;
                    }

                    for other in 0..=right.div_ceil(2).min(width - 1 - some) {
                        next[length][some + other] += first * ways[right][other] % modulo;
                    }
                }
            }

            for count in &mut next[length] {
                *count %= modulo;
            }
        }

        ways = next;
    }

    println!("{}", ways[size][wanted]);
}
