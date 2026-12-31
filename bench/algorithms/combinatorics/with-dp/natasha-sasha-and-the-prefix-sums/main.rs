use shared::{read_pair, Factorials};

const MODULO: i64 = 998_244_853;

fn main() {
    let (ups, downs) = read_pair();
    let factorials = Factorials::new(ups + downs, MODULO);
    let ways =
        |level: i64| factorials.choose(ups + downs, if level <= ups - downs { ups } else { downs + level });
    println!("{}", (1..=ups).map(ways).sum::<i64>() % MODULO);
}
