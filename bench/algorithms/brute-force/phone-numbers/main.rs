use shared::{read_int, read_text};

fn main() {
    let cards = read_int();
    let eights = read_text().matches('8').count() as i64;
    println!("{}", eights.min(cards / 11));
}
