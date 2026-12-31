use shared::read_pair;

fn main() {
    let (ships, bases) = read_pair();
    println!("{}", if ships == bases { "Yes" } else { "No" });
}
