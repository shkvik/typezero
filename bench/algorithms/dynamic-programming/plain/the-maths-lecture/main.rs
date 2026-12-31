use shared::{power, read_triple};

fn main() {
    let (length, divisor, modulo) = read_triple();
    let size = divisor as usize;
    // The ends of numbers by their rests, while no end is divisible.
    let mut states = vec![0; size];
    let mut shift = 1 % size;
    let mut answer = 0;
    states[0] = 1 % modulo;

    for place in 1..=length {
        let rest = length - place;
        let free = if rest == 0 { 1 } else { 9 * power(10, rest - 1, modulo) % modulo };
        let mut next = vec![0; size];

        for digit in 0..10 {
            for (before, ways) in states.iter().enumerate() {
                let after = (before + digit * shift) % size;

                if after != 0 || before == 0 && digit == 0 {
                    next[after] = (next[after] + ways) % modulo;
                } else if rest > 0 || digit > 0 {
                    answer = (answer + ways * free) % modulo;
                }
            }
        }

        states = next;
        shift = shift * 10 % size;
    }

    println!("{}", answer % modulo);
}
