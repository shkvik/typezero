use shared::{read_int, read_pair};

fn is_prime(value: i64) -> bool {
    let mut factor = 2;

    while factor * factor <= value {
        if value % factor == 0 {
            return false;
        }

        factor += 1;
    }

    true
}

fn main() {
    for _ in 0..read_int() {
        let (a, b) = read_pair();
        println!("{}", if a - b == 1 && is_prime(a + b) { "YES" } else { "NO" });
    }
}
