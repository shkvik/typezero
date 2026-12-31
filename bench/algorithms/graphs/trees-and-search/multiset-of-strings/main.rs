use shared::{read_triple, Series};

const MODULO: i64 = 998_244_353;

fn main() {
    let (depth, most, wanted) = read_triple();
    let size = (most.max(wanted) as usize + 1).next_power_of_two();
    let field = Series::new(2 * size, MODULO);
    // The ways for one string of a level by the largest number of the strings under it.
    let mut ways = vec![1; most as usize + 1];

    for _ in 1..depth {
        let sum = ways.iter().sum::<i64>() % MODULO;
        let both = field.product(&ways, &ways, size);
        let mut rest = sum * sum % MODULO;

        for (value, way) in (0..=most).zip(&mut ways) {
            let own = both[value as usize];
            *way = (rest + own * (most - value)) % MODULO;
            rest = (rest - own + MODULO) % MODULO;
        }
    }

    println!("{}", field.product(&ways, &ways, size)[wanted as usize]);
}
