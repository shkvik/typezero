use shared::read_pair;

fn main() {
    let (x1, y1) = read_pair();
    let (x2, y2) = read_pair();
    println!("{}", 2 * ((x1 - x2).abs().max(1) + (y1 - y2).abs().max(1) + 2));
}
