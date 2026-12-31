use shared::{read_ints, read_pair};
use std::cmp::Ordering;

fn points_for(order: impl Iterator<Item = (i64, i64)>, speed: i64) -> i64 {
    let mut passed = 0;
    order
        .map(|(score, time)| {
            passed += time;
            (score - speed * passed).max(0)
        })
        .sum()
}

fn main() {
    let (_, speed) = read_pair();
    let scores = read_ints();
    let problems: Vec<(i64, i64)> = scores.into_iter().zip(read_ints()).collect();
    let limak = points_for(problems.iter().copied(), speed);
    let radewoosh = points_for(problems.iter().rev().copied(), speed);
    let result = match limak.cmp(&radewoosh) {
        Ordering::Less => "Radewoosh",
        Ordering::Equal => "Tie",
        Ordering::Greater => "Limak",
    };

    println!("{result}");
}
