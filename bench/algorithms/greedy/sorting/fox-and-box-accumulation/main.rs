use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut strengths = read_ints();
    strengths.sort();
    let piles =
        strengths.iter().zip(0..).map(|(strength, index)| (index + strength + 1) / (strength + 1)).max();
    println!("{}", piles.unwrap());
}
