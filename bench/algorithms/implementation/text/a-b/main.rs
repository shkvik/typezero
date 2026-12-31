use shared::{read_int, read_text};

fn main() {
    for _ in 0..read_int() {
        println!("{}", read_text().split('+').map(|part| part.parse::<i64>().unwrap()).sum::<i64>());
    }
}
