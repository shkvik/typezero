use shared::{read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (zeros, ones, wanted) = read_triple();

    if ones == 0 {
        println!("{}", if (zeros - 1) % 2 == wanted { 1 } else { 0 });

        return;
    }

    let factorials = Factorials::new(zeros + ones, MODULO);
    let mut count = 0;

    for leading in 0..=zeros {
        let rest = zeros - leading + ones - 1;

        if (leading + (rest == 0) as i64) % 2 == wanted {
            count += factorials.choose(rest, ones - 1);
        }
    }

    println!("{}", count % MODULO);
}
