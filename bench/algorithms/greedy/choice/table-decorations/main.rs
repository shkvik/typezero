use shared::read_triple;

fn main() {
    let (red, green, blue) = read_triple();
    let all = red + green + blue;
    println!("{}", (all / 3).min(all - red.max(green).max(blue)));
}
