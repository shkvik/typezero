use shared::{read_int, read_text};

fn main() {
    let count = read_int();
    let hamsters = read_text();
    let extra = hamsters.matches('X').count() as i64 - count / 2;
    let (from, to) = if extra > 0 { ("X", "x") } else { ("x", "X") };
    println!("{}\n{}", extra.abs(), hamsters.replacen(from, to, extra.unsigned_abs() as usize));
}
