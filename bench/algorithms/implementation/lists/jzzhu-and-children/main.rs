use shared::{read_ints, read_pair};

fn main() {
    let (_, gift) = read_pair();
    let rounds = read_ints().into_iter().zip(1..).map(|(wish, child)| ((wish + gift - 1) / gift, child));
    let last: (i64, i64) = rounds.max().unwrap();
    println!("{}", last.1);
}
