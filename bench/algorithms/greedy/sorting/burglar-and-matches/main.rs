use shared::read_pair;
use std::cmp::Reverse;

fn main() {
    let (mut left, count) = read_pair();
    let mut containers: Vec<(i64, i64)> = (0..count).map(|_| read_pair()).collect();
    containers.sort_by_key(|(_, matches)| Reverse(*matches));
    let mut sum = 0;

    for (boxes, matches) in containers {
        let taken = left.min(boxes);
        left -= taken;
        sum += taken * matches;
    }

    println!("{sum}");
}
