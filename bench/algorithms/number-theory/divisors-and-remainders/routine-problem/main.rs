use shared::read_ints;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let numbers = read_ints();
    let first = numbers[0] * numbers[3];
    let second = numbers[1] * numbers[2];
    let large = first.max(second);
    let empty = (first - second).abs();
    let shared = common(large, empty);
    println!("{}/{}", empty / shared, large / shared);
}
