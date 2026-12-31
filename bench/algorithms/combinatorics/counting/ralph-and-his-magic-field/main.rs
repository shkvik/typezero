use shared::{power, read_triple};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (rows, columns, product) = read_triple();
    let is_possible = product == 1 || rows % 2 == columns % 2;
    println!("{}", if is_possible { power(power(2, rows - 1, MODULO), columns - 1, MODULO) } else { 0 });
}
