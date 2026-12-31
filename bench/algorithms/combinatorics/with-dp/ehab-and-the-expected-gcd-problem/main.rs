use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let size = read_int();
    let twos = size.ilog2() as usize;
    let multiples = |two: usize, three: usize| size / ((1 << two) * [1, 3][three]);
    // The ways to have the divisor 2^two * 3^three after some places.
    let mut ways = vec![[0i64; 2]; twos + 2];
    ways[twos][0] = 1;

    if twos > 0 && 3 << (twos - 1) <= size {
        ways[twos - 1][1] = 1;
    }

    for place in 1..size {
        for two in 0..=twos {
            for three in 0..2 {
                let own = multiples(two, three);
                let mut sum = ways[two][three] * (own - place).max(0);
                sum += ways[two + 1][three] * (own - multiples(two + 1, three));

                if three == 0 {
                    sum += ways[two][1] * (own - multiples(two, 1));
                }

                ways[two][three] = sum % MODULO;
            }
        }
    }

    println!("{}", ways[0][0]);
}
