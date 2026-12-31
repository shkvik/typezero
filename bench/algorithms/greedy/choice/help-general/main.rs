use shared::read_pair;

fn main() {
    let (rows, columns) = read_pair();
    let least = rows.min(columns);
    let most = rows.max(columns);
    let soldiers = match least {
        1 => most,
        2 => most / 4 * 4 + (most % 4).min(2) * 2,
        _ => (rows * columns + 1) / 2,
    };

    println!("{soldiers}");
}
