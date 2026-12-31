use shared::read_pair;
use std::collections::HashMap;

fn main() {
    let (mut weight, top) = read_pair();
    let mut stones: HashMap<i64, i64> = HashMap::new();

    for _ in 0..2 {
        let (stone, place) = read_pair();
        stones.insert(place, stone);
    }

    for height in (1..=top).rev() {
        weight = (weight + height - stones.get(&height).unwrap_or(&0)).max(0);
    }

    println!("{weight}");
}
