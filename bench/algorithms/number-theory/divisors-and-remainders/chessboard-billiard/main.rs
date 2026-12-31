use shared::read_pair;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let (rows, columns) = read_pair();
    println!("{}", common(rows - 1, columns - 1) + 1);
}
