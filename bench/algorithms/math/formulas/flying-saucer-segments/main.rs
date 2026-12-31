use shared::{power, read_pair};

fn main() {
    let (aliens, modulo) = read_pair();
    println!("{}", (power(3, aliens, modulo) + modulo - 1) % modulo);
}
