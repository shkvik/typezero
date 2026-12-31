use shared::read_pair;
use std::collections::HashMap;

fn split(sum: i64, length: i64) -> Option<Vec<i64>> {
    let mut counts: HashMap<i64, i64> = HashMap::new();
    let mut extra = length;
    let mut top = 0;

    for bit in 0..62 {
        if sum >> bit & 1 == 1 {
            counts.insert(bit, 1);
            extra -= 1;
            top = bit;
        }
    }
    if extra < 0 {
        return None;
    }

    loop {
        let count = counts.get(&top).copied().unwrap_or(0);

        if count > extra {
            break;
        }

        extra -= count;
        counts.remove(&top);
        *counts.entry(top - 1).or_insert(0) += 2 * count;
        top -= 1;
    }

    let mut powers = Vec::new();

    for bit in (top.min(0) - 1..=top).rev() {
        powers.extend((0..counts.get(&bit).copied().unwrap_or(0)).map(|_| bit));
    }

    let mut last = powers.pop().unwrap();

    for _ in 0..extra {
        last -= 1;
        powers.push(last);
    }

    powers.push(last);
    Some(powers)
}

fn main() {
    let (sum, length) = read_pair();

    match split(sum, length) {
        Some(powers) => {
            let words: Vec<String> = powers.iter().map(|power| power.to_string()).collect();
            println!("Yes\n{}", words.join(" "));
        }

        None => println!("No"),
    }
}
