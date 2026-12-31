use shared::read_triple;

fn main() {
    let (first, wanted, step) = read_triple();
    let gap = wanted - first;
    let is_member = if step == 0 { gap == 0 } else { gap % step == 0 && gap / step >= 0 };
    println!("{}", if is_member { "YES" } else { "NO" });
}
