use shared::read_pair;

fn main() {
    let (red, blue) = read_pair();
    println!("{} {}", red.max(blue) - 1, red.min(blue));
}
