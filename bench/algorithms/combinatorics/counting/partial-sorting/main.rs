use shared::{read_pair, Factorials};

fn main() {
    let (size, modulo) = read_pair();
    let factorials = Factorials::new(3 * size, modulo);
    let one = factorials.of(size);
    let two = factorials.of(2 * size);
    let side = factorials.choose(2 * size, size) * one % modulo * two % modulo;
    let cube = one * one % modulo * one % modulo;
    let mut both = 0;

    for middle in 0..=size {
        let chosen = factorials.choose(size, middle);
        both = (both + chosen * chosen % modulo * factorials.choose(2 * size - middle, size)) % modulo;
    }

    let second = 2 * side - both * cube % modulo;
    let first = 2 * two - one;
    println!("{}", (3 * factorials.of(3 * size) - second - first - 1).rem_euclid(modulo));
}
