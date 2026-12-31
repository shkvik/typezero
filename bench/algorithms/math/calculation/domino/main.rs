use shared::{read_int, read_pair};

fn main() {
    let (mut upper, mut lower) = (0, 0);
    let mut has_mixed = false;

    for _ in 0..read_int() {
        let (x, y) = read_pair();
        upper += x;
        lower += y;
        has_mixed |= (x + y) % 2 == 1;
    }

    let turns = match (upper % 2, lower % 2) {
        (0, 0) => 0,
        (1, 1) if has_mixed => 1,
        _ => -1,
    };

    println!("{turns}");
}
