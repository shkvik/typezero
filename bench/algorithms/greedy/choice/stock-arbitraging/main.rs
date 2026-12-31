use shared::{read_ints, read_triple};

fn main() {
    let (_, _, money) = read_triple();
    let buy = *read_ints().iter().min().unwrap();
    let sell = *read_ints().iter().max().unwrap();
    println!("{}", money.max(money % buy + money / buy * sell));
}
