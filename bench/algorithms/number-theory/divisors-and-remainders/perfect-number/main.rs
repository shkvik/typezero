use shared::read_int;

fn digit_sum(value: i64) -> i64 {
    if value == 0 {
        0
    } else {
        digit_sum(value / 10) + value % 10
    }
}

fn main() {
    let wanted = read_int() as usize;
    println!("{}", (1..).filter(|number| digit_sum(*number) == 10).nth(wanted - 1).unwrap());
}
