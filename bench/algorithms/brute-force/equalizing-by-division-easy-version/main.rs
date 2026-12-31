use shared::{read_ints, read_pair};
use std::collections::HashMap;

fn main() {
    let (_, needed) = read_pair();
    let needed = needed as usize;
    let mut steps: HashMap<i64, Vec<i64>> = HashMap::new();

    for number in read_ints() {
        let mut value = number;
        let mut count = 0;

        loop {
            steps.entry(value).or_default().push(count);

            if value == 0 {
                break;
            }

            value /= 2;
            count += 1;
        }
    }

    let mut best = i64::MAX;

    for counts in steps.values_mut() {
        if counts.len() >= needed {
            counts.sort();
            best = best.min(counts[..needed].iter().sum());
        }
    }

    println!("{best}");
}
