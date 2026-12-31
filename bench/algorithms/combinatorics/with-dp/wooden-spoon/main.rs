use shared::{read_int, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let height = read_int();
    let size = 1i64 << height;
    let factorials = Factorials::new(size, MODULO);
    let mut sums = vec![1; size as usize + 1];

    for level in (0..height).rev() {
        let half = 1i64 << level;
        let orders = 2 * factorials.of(half) % MODULO;
        let mut next = vec![0];

        for player in 1..=size {
            let own = factorials.choose(size - player - half, half - 1) * orders % MODULO;
            let last = player as usize - 1;
            next.push((next[last] + own * sums[last]) % MODULO);
        }

        sums = next;
    }

    let answers: Vec<String> = sums[..size as usize].iter().map(|sum| sum.to_string()).collect();
    println!("{}", answers.join("\n"));
}
