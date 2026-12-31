use shared::{read_ints, read_pair};

fn main() {
    read_pair();
    let mut first = read_ints();
    let mut second = read_ints();
    first.sort();
    second.sort();
    let both = first.iter().find(|digit| second.contains(digit));
    let (one, other) = (first[0].min(second[0]), first[0].max(second[0]));
    println!("{}", both.copied().unwrap_or(one * 10 + other));
}
