use shared::read_pair;

fn main() {
    let (red, blue) = read_pair();
    println!("{} {}", red.min(blue), (red - blue).abs() / 2);
}
