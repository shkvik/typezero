use shared::{read_int, read_ints};

fn shelves_for(room: i64) -> i64 {
    let rewards: i64 = read_ints().iter().sum();
    (rewards + room - 1) / room
}

fn main() {
    let needed = shelves_for(5) + shelves_for(10);
    println!("{}", if needed <= read_int() { "YES" } else { "NO" });
}
