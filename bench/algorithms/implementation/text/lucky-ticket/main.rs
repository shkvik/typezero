use shared::{read_int, read_text};

fn main() {
    let size = read_int() as usize;
    let digits = read_text();
    let is_lucky = digits.chars().all(|digit| matches!(digit, '4' | '7'));
    let fours = |part: &str| part.matches('4').count();
    let is_equal = fours(&digits[..size / 2]) == fours(&digits[size / 2..]);
    println!("{}", if is_lucky && is_equal { "YES" } else { "NO" });
}
