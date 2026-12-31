use shared::{power, read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, columns, points) = read_triple();
    let factorials = Factorials::new(size, MODULO);
    let points = points as usize;
    let mut ways = vec![0; points + 1];
    ways[0] = 1;

    for column in 0..size {
        let repeats = (columns - column + size - 1) / size;
        let fills: Vec<i64> =
            (0..=size).map(|count| power(factorials.choose(size, count), repeats, MODULO)).collect();
        let mut next = vec![0; points + 1];

        for sum in 0..=points.min(((column + 1) * size) as usize) {
            for count in 0..=sum.min(size as usize) {
                next[sum] = (next[sum] + ways[sum - count] * fills[count]) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", ways[points]);
}
