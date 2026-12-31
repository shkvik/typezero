use shared::read_text;

fn main() {
    let players = read_text();
    let is_dangerous = players.contains("0000000") || players.contains("1111111");
    println!("{}", if is_dangerous { "YES" } else { "NO" });
}
