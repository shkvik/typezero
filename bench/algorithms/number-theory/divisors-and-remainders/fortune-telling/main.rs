use shared::{read_int, read_ints};

fn main() {
    read_int();
    let petals = read_ints();
    let total: i64 = petals.iter().sum();
    let smallest = petals.iter().filter(|value| *value % 2 == 1).min();
    println!("{}", if total % 2 == 1 { total } else { smallest.map_or(0, |odd| total - odd) });
}
