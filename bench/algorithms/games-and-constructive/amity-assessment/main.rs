use shared::read_text;

/// The tiles along the circle, without the empty cell.
fn circle() -> String {
    let top = read_text();
    let bottom = read_text();
    top.trim().chars().chain(bottom.trim().chars().rev()).filter(|tile| *tile != 'X').collect()
}

fn main() {
    let first = circle();
    let second = circle();
    println!("{}", if first.repeat(2).contains(&second) { "YES" } else { "NO" });
}
