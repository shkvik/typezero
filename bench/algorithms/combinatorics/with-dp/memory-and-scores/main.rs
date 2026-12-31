use shared::read_ints;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let numbers = read_ints();
    let (range, turns) = (numbers[2] as usize, numbers[3] as usize);
    let width = 2 * range + 1;
    let size = 4 * range * turns + 1;
    let mut ways = vec![0; size];
    ways[0] = 1;

    for turn in 1..=2 * turns {
        let mut next = vec![0; size];
        let mut sum = 0;

        for place in 0..=turn * 2 * range {
            sum += ways[place];

            if place >= width {
                sum += MODULO - ways[place - width];
            }

            sum %= MODULO;
            next[place] = sum;
        }

        ways = next;
    }

    let least = ((2 * range * turns) as i64 + numbers[1] - numbers[0] + 1).max(0);
    println!("{}", ways.iter().skip(least as usize).sum::<i64>() % MODULO);
}
