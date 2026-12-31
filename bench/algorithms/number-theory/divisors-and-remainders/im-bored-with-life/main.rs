use shared::read_pair;

fn main() {
    let (first, second) = read_pair();
    println!("{}", (1..=first.min(second)).product::<i64>());
}
