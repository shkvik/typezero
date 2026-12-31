use shared::read_int;

/// The ways to choose the second permutation when the first one is in order.
fn count(size: usize, row: usize, columns: usize, sums: usize) -> i64 {
    if row == size {
        return 1;
    }

    let mut total = 0;

    for column in 0..size {
        let place = 1 << ((row + column) % size);

        if columns >> column & 1 == 0 && sums & place == 0 {
            total += count(size, row + 1, columns | 1 << column, sums | place);
        }
    }

    total
}

fn main() {
    let size = read_int();

    if size % 2 == 0 {
        println!("0");

        return;
    }

    let ways = count(size as usize, 1, 1, 1);
    println!("{}", (1..=size).fold(ways * size, |result, factor| result * factor % 1_000_000_007));
}
