use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let pairs = read_int() as usize;
    // The nodes of one level of the trie by the number of the open brackets.
    let mut ways = vec![0; pairs + 2];
    let mut answer = 0;
    ways[0] = 1;

    for length in 1..=2 * pairs {
        let mut next = vec![0; pairs + 2];

        for balance in 0..=pairs.min(2 * pairs - length) {
            let opened = if balance > 0 { ways[balance - 1] } else { 0 };
            next[balance] = (opened + ways[balance + 1]) % MODULO;

            if length % 2 == 1 {
                answer = (answer + next[balance]) % MODULO;
            }
        }

        ways = next;
    }

    println!("{answer}");
}
