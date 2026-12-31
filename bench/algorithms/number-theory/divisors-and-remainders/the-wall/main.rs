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
    let (x, y, from, to) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let step = x / common(x, y) * y;
    println!("{}", to / step - (from - 1) / step);
}
