use shared::read_ints;

fn next(a: i64, b: i64, c: i64, d: i64) -> i64 {
    if b - a == c - b && c - b == d - c {
        return 2 * d - c;
    }

    let is_geometric = b * b == a * c && c * c == b * d;

    if is_geometric && d * d % c == 0 {
        d * d / c
    } else {
        42
    }
}

fn main() {
    let numbers = read_ints();
    println!("{}", next(numbers[0], numbers[1], numbers[2], numbers[3]));
}
