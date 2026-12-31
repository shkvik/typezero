use shared::{read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (length, range) = read_pair();
    let factorials = Factorials::new(length, MODULO);
    let mut sums = vec![0, 1];
    let mut songs = 1;

    for signs in 1..length {
        let from = (signs - range + 1).max(0) as usize;
        let last = sums[signs as usize];
        let parts = (last - sums[from] + MODULO) % MODULO;
        sums.push((last + parts) % MODULO);
        songs += 2 * (factorials.choose(length - 1, signs) * parts % MODULO);
    }

    println!("{}", songs % MODULO);
}
