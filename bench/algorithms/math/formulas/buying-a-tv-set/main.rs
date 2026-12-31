use shared::read_ints;

fn gcd(first: i64, second: i64) -> i64 {
    if second == 0 {
        first
    } else {
        gcd(second, first % second)
    }
}

fn main() {
    let numbers = read_ints();
    let common = gcd(numbers[2], numbers[3]);
    let across = numbers[2] / common;
    let down = numbers[3] / common;
    println!("{}", (numbers[0] / across).min(numbers[1] / down));
}
