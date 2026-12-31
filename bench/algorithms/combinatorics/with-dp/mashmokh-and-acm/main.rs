use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (most, length) = read_pair();
    let most = most as usize;
    let mut ways = vec![1; most + 1];

    for _ in 1..length {
        let mut next = vec![0; most + 1];

        for number in 1..=most {
            for multiple in (number..=most).step_by(number) {
                next[multiple] = (next[multiple] + ways[number]) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", ways[1..].iter().sum::<i64>() % MODULO);
}
