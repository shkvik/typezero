use shared::read_ints;

fn common(one: i64, other: i64) -> i64 {
    if other == 0 {
        one
    } else {
        common(other, one % other)
    }
}

fn main() {
    let numbers = read_ints();
    let (n, m, x, y) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let divisor = common(numbers[4], numbers[5]);
    let wide = numbers[4] / divisor;
    let high = numbers[5] / divisor;
    let times = (n / wide).min(m / high);
    let width = times * wide;
    let height = times * high;
    let left = (x - (width + 1) / 2).max(0).min(n - width);
    let low = (y - (height + 1) / 2).max(0).min(m - height);
    println!("{} {} {} {}", left, low, left + width, low + height);
}
