use shared::read_triple;

fn main() {
    let (red, green, blue) = read_triple();
    let bouquets = |mixed: i64| mixed + (red - mixed) / 3 + (green - mixed) / 3 + (blue - mixed) / 3;
    println!("{}", (0..=red.min(green).min(blue).min(2)).map(bouquets).max().unwrap());
}
