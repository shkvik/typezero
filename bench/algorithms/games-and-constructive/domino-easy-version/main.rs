use shared::{read_int, read_triple};

fn is_possible(rows: i64, columns: i64, across: i64) -> bool {
    if rows % 2 == 1 {
        let rest = across - columns / 2;

        return rest >= 0 && rest % 2 == 0;
    }
    if columns % 2 == 1 {
        return is_possible(columns, rows, rows * columns / 2 - across);
    }

    across % 2 == 0
}

fn main() {
    for _ in 0..read_int() {
        let (rows, columns, across) = read_triple();
        println!("{}", if is_possible(rows, columns, across) { "YES" } else { "NO" });
    }
}
