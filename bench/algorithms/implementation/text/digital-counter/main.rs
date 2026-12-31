use shared::read_text;

const GOOD: [i64; 10] = [2, 7, 2, 3, 3, 4, 2, 5, 1, 2];

fn main() {
    println!("{}", read_text().bytes().map(|digit| GOOD[(digit - b'0') as usize]).product::<i64>());
}
