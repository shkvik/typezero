use shared::{power, read_int, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let count = read_int();

    if count % 2 == 1 {
        println!("0");

        return;
    }

    let factorials = Factorials::new(count, MODULO);
    let trees: Vec<i64> = (0..=count).map(|size| power(size, size - 1, MODULO)).collect();
    let mut total = 0;
    // An edge between the first and the last vertex splits the tree into two parts.
    for size in 1..count {
        let pairs = trees[size as usize] * trees[(count - size) as usize] % MODULO;
        let own = factorials.choose(count - 2, size - 1) * pairs % MODULO;
        total += if size % 2 == 0 { own } else { MODULO - own };
    }

    println!("{}", total % MODULO);
}
