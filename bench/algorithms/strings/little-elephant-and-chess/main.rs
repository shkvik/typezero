use shared::read_text;

fn main() {
    let is_proper = (0..8).all(|_| matches!(read_text().as_str(), "WBWBWBWB" | "BWBWBWBW"));
    println!("{}", if is_proper { "YES" } else { "NO" });
}
