use shared::{read_int, read_ints};

fn main() {
    let friends = read_int();
    let fingers: i64 = read_ints().iter().sum();
    println!("{}", (1..=5).filter(|own| (fingers + own) % (friends + 1) != 1).count());
}
