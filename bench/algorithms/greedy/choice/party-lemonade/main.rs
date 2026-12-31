use shared::{read_ints, read_pair};

fn main() {
    let (_, liters) = read_pair();
    let mut costs = read_ints();

    for index in 1..costs.len() {
        costs[index] = costs[index].min(2 * costs[index - 1]);
    }

    let mut left = liters;
    let mut spent = 0;
    let mut best = i64::MAX;

    for index in (0..costs.len()).rev() {
        let volume = 1 << index;
        spent += left / volume * costs[index];
        left %= volume;
        best = best.min(if left > 0 { spent + costs[index] } else { spent });
    }

    println!("{best}");
}
