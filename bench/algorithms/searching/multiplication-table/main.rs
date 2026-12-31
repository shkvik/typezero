use shared::read_triple;

fn main() {
    let (rows, columns, place) = read_triple();
    let not_above = |value: i64| -> i64 { (1..=rows).map(|row| columns.min(value / row)).sum() };
    let mut low = 1;
    let mut high = rows * columns;

    while low < high {
        let middle = (low + high) / 2;

        if not_above(middle) >= place {
            high = middle;
        } else {
            low = middle + 1;
        }
    }

    println!("{low}");
}
