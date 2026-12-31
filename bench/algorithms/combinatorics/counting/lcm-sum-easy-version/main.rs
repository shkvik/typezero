use shared::{read_int, read_pair};

fn main() {
    for _ in 0..read_int() {
        let (low, high) = read_pair();
        let size = high - low + 1;
        let mut divisors = vec![0; high as usize + 1];
        let mut bad = 0;

        for divisor in low as usize..=high as usize {
            for number in (2 * divisor..=high as usize).step_by(divisor) {
                bad += divisors[number];
                divisors[number] += 1;
            }
        }

        bad += (high / 6 - (low + 2) / 3 + 1).max(0);
        bad += (high / 15 - (low + 5) / 6 + 1).max(0);
        println!("{}", size * (size - 1) * (size - 2) / 6 - bad);
    }
}
