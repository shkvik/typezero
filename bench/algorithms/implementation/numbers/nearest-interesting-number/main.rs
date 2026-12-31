use shared::read_int;

fn digit_sum(value: i64) -> i64 {
    if value == 0 {
        0
    } else {
        value % 10 + digit_sum(value / 10)
    }
}

fn main() {
    println!("{}", (read_int()..).find(|value| digit_sum(*value) % 4 == 0).unwrap());
}
