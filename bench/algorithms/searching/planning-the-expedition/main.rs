use shared::{read_ints, read_pair};

fn main() {
    let (people, _) = read_pair();
    let mut counts = [0; 101];

    for kind in read_ints() {
        counts[kind as usize] += 1;
    }

    let feeds = |length: &i64| counts.iter().map(|count| count / length).sum::<i64>() >= people;
    println!("{}", (1..=100).rev().find(feeds).unwrap_or(0));
}
