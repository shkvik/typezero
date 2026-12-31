use shared::{read_ints, read_pair};

fn main() {
    let (_, length) = read_pair();
    let first = read_ints();
    let second = read_ints();
    let is_same = (0..length).any(|shift| {
        let mut moved: Vec<i64> = second.iter().map(|place| (place + shift) % length).collect();
        moved.sort();
        moved == first
    });

    println!("{}", if is_same { "YES" } else { "NO" });
}
