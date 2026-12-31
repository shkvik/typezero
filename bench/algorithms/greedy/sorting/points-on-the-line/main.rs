use shared::{read_ints, read_pair};

fn main() {
    let (_, diameter) = read_pair();
    let points = read_ints();
    let kept = points
        .iter()
        .map(|low| points.iter().filter(|point| (*low..=low + diameter).contains(point)).count());
    println!("{}", points.len() - kept.max().unwrap());
}
