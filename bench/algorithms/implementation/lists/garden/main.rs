use shared::{read_ints, read_pair};

fn main() {
    let (_, length) = read_pair();
    let hours =
        read_ints().iter().filter(|bucket| length % **bucket == 0).map(|bucket| length / bucket).min();
    println!("{}", hours.unwrap());
}
