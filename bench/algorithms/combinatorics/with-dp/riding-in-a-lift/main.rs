use shared::read_ints;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let numbers = read_ints();
    let (floors, secret) = (numbers[0] as usize, numbers[2] as usize);
    let mut ways = vec![0; floors + 1];
    ways[numbers[1] as usize] = 1;

    for _ in 0..numbers[3] {
        let mut sums = vec![0];

        for floor in 1..=floors {
            sums.push((sums[floor - 1] + ways[floor]) % MODULO);
        }

        let mut next = vec![0; floors + 1];

        for floor in (1..=floors).filter(|floor| *floor != secret) {
            let (low, high) =
                if floor < secret { (0, (floor + secret - 1) / 2) } else { ((floor + secret) / 2, floors) };
            next[floor] = (sums[high] - sums[low] - ways[floor] + 2 * MODULO) % MODULO;
        }

        ways = next;
    }

    println!("{}", ways.iter().sum::<i64>() % MODULO);
}
