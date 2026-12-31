use shared::read_pair;

fn main() {
    let (first, second) = read_pair();
    println!("{}", (1..=first).map(|x| (second + x % 5) / 5).sum::<i64>());
}
