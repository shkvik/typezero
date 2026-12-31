use shared::read_triple;

/// Fish, rabbit and chicken by their number.
const WEEK: [usize; 7] = [0, 1, 2, 0, 2, 1, 0];

fn days_from(start: usize, mut left: [i64; 3]) -> i64 {
    for days in 0.. {
        let food = WEEK[(start + days) % 7];

        if left[food] == 0 {
            return days as i64;
        }

        left[food] -= 1;
    }

    0
}

fn main() {
    let (fish, rabbit, chicken) = read_triple();
    let weeks = (fish / 3).min(rabbit / 2).min(chicken / 2);
    let left = [fish - 3 * weeks, rabbit - 2 * weeks, chicken - 2 * weeks];
    let days = (0..7).map(|start| days_from(start, left)).max().unwrap();
    println!("{}", 7 * weeks + days);
}
