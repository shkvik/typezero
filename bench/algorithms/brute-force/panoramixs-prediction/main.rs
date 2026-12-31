use shared::read_pair;

fn is_prime(value: i64) -> bool {
    value > 1
        && (2..value).take_while(|divisor| divisor * divisor <= value).all(|divisor| value % divisor != 0)
}

fn main() {
    let (first, second) = read_pair();
    let next = (first + 1..).find(|value| is_prime(*value)).unwrap();
    println!("{}", if next == second { "YES" } else { "NO" });
}
