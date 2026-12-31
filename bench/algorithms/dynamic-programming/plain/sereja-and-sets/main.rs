use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, chosen) = read_pair();
    let size = size as usize;
    let mut powers = vec![1];

    for exponent in 0..size * size {
        powers.push(powers[exponent] * 2 % MODULO);
    }

    let mut ways = vec![0; size + 1];
    ways[0] = 1;

    for _ in 0..chosen {
        ways = (0..=size)
            .map(|end| {
                (0..end).fold(0, |sum, last| {
                    let own = ways[last] * (powers[end - last] - 1) % MODULO;
                    (sum + own * powers[last * (end - last)]) % MODULO
                })
            })
            .collect();
    }

    let total =
        (0..=size).fold(0, |total, last| (total + ways[last] * powers[last * (size - last)]) % MODULO);
    println!("{total}");
}
