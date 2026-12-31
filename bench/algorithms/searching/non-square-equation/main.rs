use shared::read_int;

fn digit_sum(value: i64) -> i64 {
    let mut sum = 0;
    let mut rest = value;

    while rest > 0 {
        sum += rest % 10;
        rest /= 10;
    }

    sum
}

fn main() {
    let size = read_int();
    let middle = (size as f64).sqrt() as i64;
    let root = ((middle - 100).max(1)..=middle + 1).find(|x| x * (x + digit_sum(*x)) == size);
    println!("{}", root.unwrap_or(-1));
}
