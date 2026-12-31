use shared::read_pair;

fn main() {
    let (candies, taken) = read_pair();
    println!("{}", if taken == 1 { candies } else { (2 << candies.ilog2()) - 1 });
}
