use shared::read_int;

fn without_zeros(value: i64) -> i64 {
    value.to_string().replace('0', "").parse().unwrap()
}

fn main() {
    let first = read_int();
    let second = read_int();
    let is_same = without_zeros(first) + without_zeros(second) == without_zeros(first + second);
    println!("{}", if is_same { "YES" } else { "NO" });
}
