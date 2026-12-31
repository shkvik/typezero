use shared::{power, read_ints};

fn main() {
    let sizes = read_ints();
    let places = read_ints();
    let covered = if places[0..2] == places[2..4] { 0 } else { sizes[3] * sizes[4] };
    println!("{}", power(sizes[2], sizes[0] * sizes[1] - covered, 1_000_000_007));
}
