use shared::{power, read_triple, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (spots, trees, height) = read_triple();
    let factorials = Factorials::new(spots + trees, MODULO);
    let free = spots - (height + 1) * trees;
    let mut alleys = 0;

    for count in (0..=trees).take_while(|count| count * height <= free) {
        let chosen = factorials.choose(trees, count) * power(2, trees - count, MODULO) % MODULO;
        let part = chosen * factorials.choose(free - count * height + trees, trees) % MODULO;
        alleys += if count % 2 == 0 { part } else { MODULO - part };
    }

    println!("{}", alleys % MODULO);
}
