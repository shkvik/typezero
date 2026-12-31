use shared::read_int;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let size = read_int() - 1;
    println!("{}", (1..=size).filter(|number| common(*number, size) == 1).count());
}
