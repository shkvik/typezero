use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (size, pairs) = read_pair();
    let factorials = Factorials::new(size, MODULO);

    if pairs >= size {
        println!("0");

        return;
    }
    if pairs == 0 {
        println!("{}", factorials.of(size));

        return;
    }

    let rows = size - pairs;
    let mut onto = 0;

    for free in 0..rows {
        let ways = factorials.choose(rows, free) * power(rows - free, size, MODULO) % MODULO;
        onto += if free % 2 == 0 { ways } else { MODULO - ways };
    }

    println!("{}", 2 * factorials.choose(size, rows) % MODULO * (onto % MODULO) % MODULO);
}
