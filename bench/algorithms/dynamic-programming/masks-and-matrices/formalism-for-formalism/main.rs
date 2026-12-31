use shared::{read_int, read_pair};

const MODULO: i64 = 998_244_353;

fn main() {
    let length = read_int();
    let mut near = [0; 10];

    for _ in 0..read_int() {
        let (first, second) = read_pair();
        near[first as usize] |= 1 << second;
        near[second as usize] |= 1 << first;
    }

    // The digits that can not be put next: a smaller one could have been moved before.
    let mut ways = vec![0; 1024];
    ways[0] = 1;

    for _ in 0..length {
        let mut next = vec![0; 1024];

        for (mask, count) in ways.iter().enumerate() {
            for digit in (0..10).filter(|digit| mask >> digit & 1 == 0) {
                let goal: usize = near[digit] & ((1 << digit) - 1 | mask);
                next[goal] = (next[goal] + count) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", ways.iter().sum::<i64>() % MODULO);
}
