use shared::{read_int, read_text};

fn main() {
    let size = read_int() as usize;
    let mut first = read_text().into_bytes();
    let mut second = first.split_off(size);
    first.sort();
    second.sort();
    let is_less = first.iter().zip(&second).all(|(one, other)| one < other);
    let is_more = first.iter().zip(&second).all(|(one, other)| one > other);
    println!("{}", if is_less || is_more { "YES" } else { "NO" });
}
