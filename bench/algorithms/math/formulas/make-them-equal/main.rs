use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut values = read_ints();
    values.sort();
    values.dedup();
    let step = match values[..] {
        [_] => 0,
        [low, high] if (high - low) % 2 == 0 => (high - low) / 2,
        [low, high] => high - low,
        [low, middle, high] if high - middle == middle - low => middle - low,
        _ => -1,
    };

    println!("{step}");
}
