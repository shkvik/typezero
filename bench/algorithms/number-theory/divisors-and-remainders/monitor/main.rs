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
    let (a, b, x, y) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let shared = common(x, y);
    let (width, height) = (x / shared, y / shared);
    let times = (a / width).min(b / height);
    println!("{} {}", times * width, times * height);
}
