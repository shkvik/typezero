use shared::{read_int, read_ints};
use std::cmp::Reverse;

fn main() {
    let wanted = read_int();
    let mut growth = read_ints();
    growth.sort_by_key(|own| Reverse(*own));
    let mut height = 0;
    let mut months = 0;

    while height < wanted && months < growth.len() {
        height += growth[months];
        months += 1;
    }
    if height >= wanted {
        println!("{months}");
    } else {
        println!("-1");
    }
}
