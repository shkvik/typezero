use shared::{read_int, read_ints};

fn main() {
    let mut left = read_int();
    let prices = read_ints();
    let least = *prices.iter().min().unwrap();
    let mut digits = String::new();

    for length in (1..=left / least).rev() {
        let digit = (0..9).rev().find(|digit| left - prices[*digit] >= (length - 1) * least).unwrap();
        digits += &(digit + 1).to_string();
        left -= prices[digit];
    }

    println!("{}", if digits.is_empty() { "-1" } else { &digits });
}
