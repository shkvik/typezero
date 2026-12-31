use shared::read_pair;

fn chessmen(rows: i64, columns: i64) -> i64 {
    match (rows, columns) {
        (1, _) => columns / 6 * 6 + 2 * (columns % 6 - 3).max(0),
        (2, 2) => 0,
        (2, 3 | 7) => 2 * columns - 2,
        _ => rows * columns / 2 * 2,
    }
}

fn main() {
    let (first, second) = read_pair();
    println!("{}", chessmen(first.min(second), first.max(second)));
}
