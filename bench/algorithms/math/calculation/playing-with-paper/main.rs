use shared::read_pair;

fn ships(a: i64, b: i64) -> i64 {
    if b == 0 {
        0
    } else {
        a / b + ships(b, a % b)
    }
}

fn main() {
    let (a, b) = read_pair();
    println!("{}", ships(a, b));
}
