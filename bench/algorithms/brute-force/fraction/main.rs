use shared::read_int;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let sum = read_int();
    let mut over = (sum - 1) / 2;

    while common(over, sum - over) != 1 {
        over -= 1;
    }

    println!("{} {}", over, sum - over);
}
