use shared::read_pair;

fn main() {
    let (even, odd) = read_pair();
    println!("{}", if (even - odd).abs() <= 1 && even + odd > 0 { "YES" } else { "NO" });
}
