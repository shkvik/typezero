use shared::read_pair;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let (number, zeroes) = read_pair();
    let unit = 10i64.pow(zeroes as u32);
    println!("{}", number / common(number, unit) * unit);
}
