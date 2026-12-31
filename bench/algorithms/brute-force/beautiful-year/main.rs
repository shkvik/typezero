use shared::read_int;
use std::collections::HashSet;

fn main() {
    let is_beautiful = |year: &i64| year.to_string().chars().collect::<HashSet<char>>().len() == 4;
    println!("{}", (read_int() + 1..).find(is_beautiful).unwrap());
}
