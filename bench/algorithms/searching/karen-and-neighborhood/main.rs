use shared::read_pair;
use std::collections::HashMap;

/// How many people settle at least at a distance from the others on a free part of the street.
fn settled(size: i64, distance: i64, known: &mut HashMap<i64, i64>) -> i64 {
    let middle = (size + 1) / 2;

    if middle < distance || size <= 0 {
        return 0;
    }
    if let Some(ready) = known.get(&size) {
        return *ready;
    }

    let own = 1 + settled(middle - 1, distance, known) + settled(size - middle, distance, known);
    known.insert(size, own);
    own
}

fn find(houses: i64, person: i64) -> i64 {
    if person <= 2 {
        return if person == 1 { 1 } else { houses };
    }

    let count = |length: i64, distance: i64| settled(length, distance, &mut HashMap::new());
    let wanted = person - 2;
    let mut low = 1;
    let mut high = houses;

    while high - low > 1 {
        let middle = low + (high - low) / 2;

        if count(houses - 2, middle) >= wanted {
            low = middle;
        } else {
            high = middle;
        }
    }

    let mut rank = wanted - count(houses - 2, low + 1);
    let mut left = 1;
    let mut length = houses - 2;

    loop {
        let middle = (length + 1) / 2;

        if middle <= low {
            return if low == 1 { left + rank } else { left + middle };
        }

        let first = count(middle - 1, low) - count(middle - 1, low + 1);

        if rank <= first {
            length = middle - 1;
        } else {
            rank -= first;
            left += middle;
            length -= middle;
        }
    }
}

fn main() {
    let (houses, person) = read_pair();
    println!("{}", find(houses, person));
}
