use shared::read_triple;

fn main() {
    let (a, b, c) = read_triple();
    let fights = [(a, b), (b, c), (a, c)];
    let wins = fights.iter().filter(|(x, y)| x % 2 == y % 2).map(|(x, y)| *x.max(y));
    println!("{}", wins.min().unwrap());
}
