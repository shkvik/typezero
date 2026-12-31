use shared::read_triple;

fn largest(first: i64, second: i64, cuts: i64) -> i64 {
    let along = cuts.min(first - 1);
    let rest = cuts - along;

    if rest > second - 1 {
        -1
    } else {
        first / (along + 1) * (second / (rest + 1))
    }
}

fn main() {
    let (rows, columns, cuts) = read_triple();
    println!("{}", largest(rows, columns, cuts).max(largest(columns, rows, cuts)));
}
