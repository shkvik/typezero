use shared::{read_int, read_ints};

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let count = read_int();
    println!("{}", count * read_ints().into_iter().fold(0, common));
}
