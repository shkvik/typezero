use shared::read_triple;

fn main() {
    let (side, x, y) = read_triple();
    let (low, high) = (x.min(y), x.max(y));
    println!(
        "{}",
        if low > 0 && high < side {
            0
        } else if low < 0 || high > side {
            2
        } else {
            1
        }
    );
}
