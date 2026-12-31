use shared::{power, read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (rows, columns, colors) = read_triple();

    if columns == 1 {
        println!("{}", power(colors, rows, MODULO));

        return;
    }

    let factorials = Factorials::new(rows.max(colors), MODULO);
    let most = rows.min(colors);
    let middles: Vec<i64> = (0..=most).map(|count| power(count, rows * (columns - 2), MODULO)).collect();
    let mut total = 0;

    for count in 1..=most {
        let mut onto = 0;

        for used in 0..=count {
            let part = factorials.choose(count, used) * power(used, rows, MODULO) % MODULO;
            onto += if (count - used) % 2 == 0 { part } else { MODULO - part };
        }

        onto %= MODULO;
        let mut pairs = 0;

        for shared in 0..=count {
            let own = count - shared;
            let ways = factorials.choose(count, shared) * factorials.choose(colors - count, own) % MODULO;
            pairs = (pairs + ways * middles[shared as usize]) % MODULO;
        }

        let sides = onto * onto % MODULO * pairs % MODULO;
        total = (total + sides * factorials.choose(colors, count)) % MODULO;
    }

    println!("{total}");
}
