use shared::read_pair;

fn diagonals(size: i64) -> i64 {
    (2..=size).step_by(2).map(|length| size - length + 1).sum()
}

fn main() {
    let (width, height) = read_pair();
    println!("{}", diagonals(width) * diagonals(height));
}
