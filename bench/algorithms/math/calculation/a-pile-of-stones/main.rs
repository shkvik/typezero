use shared::{read_int, read_text};

fn main() {
    read_int();
    let step = |stones: i64, sign: char| if sign == '+' { stones + 1 } else { (stones - 1).max(0) };
    println!("{}", read_text().chars().fold(0, step));
}
