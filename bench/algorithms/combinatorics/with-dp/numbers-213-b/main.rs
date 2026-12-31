use shared::{read_int, read_ints, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let most = read_int();
    let needed = read_ints();
    let factorials = Factorials::new(most, MODULO);
    let mut ways = vec![0; most as usize + 1];
    ways[0] = 1;

    for digit in (0..10).rev() {
        let mut next = vec![0; most as usize + 1];

        for length in 0..=most {
            // A nought can not be the first digit.
            let places = if digit == 0 { length - 1 } else { length };

            for count in needed[digit]..=length {
                let own = ways[(length - count) as usize] * factorials.choose(places, count) % MODULO;
                next[length as usize] = (next[length as usize] + own) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", ways[1..].iter().sum::<i64>() % MODULO);
}
