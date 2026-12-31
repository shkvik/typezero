use shared::read_pair;
use std::collections::HashSet;

fn main() {
    let (a, b) = read_pair();
    let (c, d) = read_pair();
    let screams = |step: i64, start: i64| (0..=100).map(move |times| start + times * step);
    let known: HashSet<i64> = screams(a, b).collect();
    println!("{}", screams(c, d).find(|time| known.contains(time)).unwrap_or(-1));
}
