use shared::{read_int, read_ints, read_pair};

fn main() {
    let (mut first, mut second) = read_pair();
    read_int();
    let mut parts = read_ints();
    let last = parts.len() - 1;

    if last > 0 && parts[last] == 1 {
        parts.pop();
        parts[last - 1] += 1;
    }

    let mut own = Vec::new();

    while second > 0 {
        own.push(first / second);
        (first, second) = (second, first % second);
    }

    println!("{}", if own == parts { "YES" } else { "NO" });
}
