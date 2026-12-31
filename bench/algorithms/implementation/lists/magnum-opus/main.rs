use shared::read_ints;

fn main() {
    let counts = read_ints().into_iter().zip([1, 1, 2, 7, 4]).map(|(have, part)| have / part);
    println!("{}", counts.min().unwrap());
}
