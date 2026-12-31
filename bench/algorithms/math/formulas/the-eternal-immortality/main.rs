use shared::read_pair;

fn main() {
    let (a, b) = read_pair();
    let digit = (a + 1..=b.min(a + 10)).fold(1, |digit, factor| digit * (factor % 10) % 10);
    println!("{digit}");
}
