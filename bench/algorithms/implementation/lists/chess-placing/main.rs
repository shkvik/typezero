use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut pieces = read_ints();
    pieces.sort();
    let moves_to = |first: i64| -> i64 {
        pieces.iter().zip((first..).step_by(2)).map(|(place, goal)| (place - goal).abs()).sum()
    };

    println!("{}", moves_to(1).min(moves_to(2)));
}
