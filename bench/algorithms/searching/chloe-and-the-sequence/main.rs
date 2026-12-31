use shared::read_pair;

fn main() {
    let (_, place) = read_pair();
    println!("{}", place.trailing_zeros() + 1);
}
