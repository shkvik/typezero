use shared::read_int;

fn count(value: i64, most: i64) -> i64 {
    if value > most {
        0
    } else {
        1 + count(value * 10, most) + count(value * 10 + 1, most)
    }
}

fn main() {
    println!("{}", count(1, read_int()));
}
