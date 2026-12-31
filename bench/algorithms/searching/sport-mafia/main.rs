use shared::read_pair;

fn main() {
    let (moves, candies) = read_pair();
    let puts = (1..).find(|puts| puts * (puts + 1) / 2 - (moves - puts) >= candies).unwrap();
    println!("{}", moves - puts);
}
