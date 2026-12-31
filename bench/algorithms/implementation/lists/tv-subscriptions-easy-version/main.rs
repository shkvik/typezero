use shared::{read_int, read_ints, read_triple};
use std::collections::HashSet;

fn main() {
    for _ in 0..read_int() {
        let (_, _, days) = read_triple();
        let shows = read_ints();
        let subscriptions =
            shows.windows(days as usize).map(|part| part.iter().collect::<HashSet<&i64>>().len());
        println!("{}", subscriptions.min().unwrap());
    }
}
