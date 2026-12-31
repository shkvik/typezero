use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (people, degree) = read_pair();
    // The ways to split so many things into so many parts.
    let mut ways = vec![0; degree as usize + 1];
    ways[0] = 1;

    for row in 1..=degree as usize {
        for parts in (1..=row).rev() {
            ways[parts] = (ways[parts] * parts as i64 + ways[parts - 1]) % MODULO;
        }

        ways[0] = 0;
    }

    let mut total = 0;
    let mut falling = 1;

    for parts in 1..=people.min(degree) {
        falling = falling * (people - parts + 1) % MODULO;
        let term = ways[parts as usize] * falling % MODULO;
        total = (total + term * power(2, people - parts, MODULO)) % MODULO;
    }

    println!("{total}");
}
