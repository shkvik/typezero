use shared::{read_int, read_ints, read_pair};

fn main() {
    let (count, fine) = read_pair();
    let mut hooks = read_ints();
    let guests = read_int();
    hooks.sort();
    let paid: i64 = hooks.iter().take(guests as usize).sum();
    println!("{}", paid - (guests - count).max(0) * fine);
}
