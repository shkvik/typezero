use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut weights = read_ints();
    weights.sort();
    let mut best = i64::MAX;

    for first in 0..weights.len() {
        for second in first + 1..weights.len() {
            let mut paired = weights.clone();
            paired.remove(second);
            paired.remove(first);
            best = best.min(paired.chunks(2).map(|pair| pair[1] - pair[0]).sum());
        }
    }

    println!("{best}");
}
