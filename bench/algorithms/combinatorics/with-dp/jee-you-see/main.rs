use shared::{read_ints, Factorials};

const MODULO: i64 = 1_000_000_007;

/// The arrays with the given xor and a sum up to the limit, bit after bit from the highest one.
fn up_to(factorials: &Factorials, count: i64, xor: i64, limit: i64) -> i64 {
    let most = 2 * count + 2;
    let mut ways = vec![0; most as usize + 1];
    ways[0] = 1;

    for bit in (0..=60).rev() {
        let mut next = vec![0; most as usize + 1];

        for (left, way) in ways.iter().enumerate() {
            if *way == 0 {
                continue;
            }

            let room = most.min(2 * left as i64 + (limit >> bit & 1));

            for ones in (xor >> bit & 1..=room.min(count)).step_by(2) {
                let place = &mut next[(room - ones) as usize];
                *place = (*place + way * factorials.choose(count, ones)) % MODULO;
            }
        }

        ways = next;
    }

    ways.iter().sum::<i64>() % MODULO
}

fn main() {
    let numbers = read_ints();
    let (count, xor) = (numbers[0], numbers[3]);
    let factorials = Factorials::new(count, MODULO);
    let high = up_to(&factorials, count, xor, numbers[2]);
    let low = up_to(&factorials, count, xor, numbers[1] - 1);
    println!("{}", (high - low + MODULO) % MODULO);
}
