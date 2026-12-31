use shared::read_pair;

fn main() {
    let (points, area) = read_pair();
    println!("{}", (area + points - 1) / points);
}
