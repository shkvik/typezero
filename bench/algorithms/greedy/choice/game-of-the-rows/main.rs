use shared::{read_ints, read_pair};

fn can_seat(rows: i64, groups: &[i64]) -> bool {
    let (mut fours, mut twos, mut ones) = (rows, 2 * rows, 0);
    let (mut pairs, mut singles) = (0, 0);

    for group in groups {
        let mut left = *group;

        while left >= 3 {
            if fours > 0 {
                fours -= 1;
                left -= 4;
            } else if twos > 0 {
                twos -= 1;
                left -= 2;
            } else {
                return false;
            }
        }
        if left == 2 {
            pairs += 1;
        } else if left == 1 {
            singles += 1;
        }
    }

    for _ in 0..pairs {
        if twos > 0 {
            twos -= 1;
        } else if fours > 0 {
            fours -= 1;
            ones += 1;
        } else {
            singles += 2;
        }
    }

    singles <= ones + twos + 2 * fours
}

fn main() {
    let (rows, _) = read_pair();
    println!("{}", if can_seat(rows, &read_ints()) { "YES" } else { "NO" });
}
