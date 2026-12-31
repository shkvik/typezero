use shared::{read_pair, read_text};
use std::collections::HashMap;

fn together(last: &HashMap<char, Vec<i64>>, length: usize, wanted: i64) -> Vec<i64> {
    let mut result = vec![0; length + 1];

    for counts in last.values() {
        for (sum, count) in result.iter_mut().zip(counts) {
            *sum = wanted.min(*sum + count);
        }
    }

    result
}

fn main() {
    let (length, wanted) = read_pair();
    let size = length as usize;
    let mut last: HashMap<char, Vec<i64>> = HashMap::new();

    for letter in read_text().chars() {
        let mut before = together(&last, size, wanted);
        before.rotate_right(1);
        before[0] = 0;
        before[1] = 1;
        last.insert(letter, before);
    }

    let mut counts = together(&last, size, wanted);
    counts[0] = 1;
    let mut left = wanted;
    let mut price = 0;

    for kept in (0..=size).rev() {
        let taken = left.min(counts[kept]);
        price += taken * (size - kept) as i64;
        left -= taken;
    }

    println!("{}", if left > 0 { -1 } else { price });
}
