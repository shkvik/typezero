use shared::{read_ints, read_pair};

fn main() {
    let (_, rent) = read_pair();
    let gain = read_ints().windows(2).map(|pair| pair[0] - pair[1] - rent).max();
    println!("{}", gain.unwrap().max(0));
}
