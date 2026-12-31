use shared::read_text;

fn main() {
    let necklace = read_text();
    let pearls = necklace.matches('o').count();
    let links = necklace.len() - pearls;
    println!("{}", if pearls == 0 || links % pearls == 0 { "YES" } else { "NO" });
}
