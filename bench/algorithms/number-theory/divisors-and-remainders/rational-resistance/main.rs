use shared::read_pair;

fn resistors(a: i64, b: i64) -> i64 {
    if b == 0 {
        0
    } else {
        a / b + resistors(b, a % b)
    }
}

fn main() {
    let (a, b) = read_pair();
    println!("{}", resistors(a, b));
}
