use shared::read_pair;
use std::collections::HashSet;

fn main() {
    let (from, to) = read_pair();
    let is_distinct = |number: &i64| {
        let digits = number.to_string();
        digits.bytes().collect::<HashSet<u8>>().len() == digits.len()
    };

    println!("{}", (from..=to).find(is_distinct).unwrap_or(-1));
}
