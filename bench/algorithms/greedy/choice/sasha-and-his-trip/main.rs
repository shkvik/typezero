use shared::read_pair;

fn main() {
    let (cities, tank) = read_pair();
    println!("{}", tank.min(cities - 1) + (2..=cities - tank).sum::<i64>());
}
