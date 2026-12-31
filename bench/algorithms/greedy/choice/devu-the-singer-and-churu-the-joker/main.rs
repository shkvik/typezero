use shared::{read_ints, read_pair};

fn main() {
    let (songs, duration) = read_pair();
    let singing: i64 = read_ints().iter().sum();
    let is_possible = singing + 10 * (songs - 1) <= duration;
    println!("{}", if is_possible { (duration - singing) / 5 } else { -1 });
}
