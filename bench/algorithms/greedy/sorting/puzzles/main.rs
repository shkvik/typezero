use shared::{read_ints, read_pair};

fn main() {
    let (students, _) = read_pair();
    let mut puzzles = read_ints();
    puzzles.sort();
    let gaps = puzzles.windows(students as usize).map(|part| part[part.len() - 1] - part[0]);
    println!("{}", gaps.min().unwrap());
}
