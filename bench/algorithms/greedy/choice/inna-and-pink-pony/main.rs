use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (n, m, i) = (numbers[0], numbers[1], numbers[2]);
    let (j, a, b) = (numbers[3], numbers[4], numbers[5]);

    if (i == 1 || i == n) && (j == 1 || j == m) {
        println!("0");

        return;
    }

    let mut best: Option<i64> = None;

    if a < n && b < m {
        for rows in [i - 1, n - i] {
            for columns in [j - 1, m - j] {
                let is_reached = rows % a == 0 && columns % b == 0 && rows / a % 2 == columns / b % 2;

                if is_reached {
                    let steps = (rows / a).max(columns / b);
                    best = Some(best.map_or(steps, |best| best.min(steps)));
                }
            }
        }
    }

    match best {
        Some(steps) => println!("{steps}"),
        None => println!("Poor Inna and pony!"),
    }
}
