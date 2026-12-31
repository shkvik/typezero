use shared::{read_ints, read_triple};

fn main() {
    let (count, white, black) = read_triple();
    let suits = read_ints();
    let mut cost = 0;
    let mut is_possible = true;

    for left in 0..(count as usize + 1) / 2 {
        let right = suits.len() - 1 - left;
        cost += match (suits[left], suits[right]) {
            (2, 2) => white.min(black) * if left == right { 1 } else { 2 },
            (2, 0) | (0, 2) => white,
            (2, 1) | (1, 2) => black,
            (one, other) => {
                is_possible &= one == other;
                0
            }
        };
    }

    println!("{}", if is_possible { cost } else { -1 });
}
