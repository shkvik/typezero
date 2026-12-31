use shared::read_pair;

fn main() {
    let (apartments, inhabited) = read_pair();
    let free = apartments - inhabited;
    println!("{} {}", if free == 0 || inhabited == 0 { 0 } else { 1 }, free.min(2 * inhabited));
}
