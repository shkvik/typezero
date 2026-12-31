use shared::read_triple;

fn main() {
    let (width, height, stone) = read_triple();
    let stones_for = |side: i64| (side + stone - 1) / stone;
    println!("{}", stones_for(width) * stones_for(height));
}
