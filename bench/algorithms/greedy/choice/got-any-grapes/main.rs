use shared::read_triple;

fn main() {
    let (x, y, z) = read_triple();
    let (green, purple, black) = read_triple();
    let is_enough = green >= x && green - x + purple >= y && green + purple + black >= x + y + z;
    println!("{}", if is_enough { "YES" } else { "NO" });
}
