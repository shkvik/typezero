use shared::{read_ints, read_pair};

fn main() {
    let (_, place) = read_pair();
    let scores = read_ints();
    let least = scores[place as usize - 1].max(1);
    println!("{}", scores.iter().filter(|score| **score >= least).count());
}
