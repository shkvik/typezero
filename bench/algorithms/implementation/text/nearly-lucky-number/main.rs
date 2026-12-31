use shared::read_text;

fn main() {
    let lucky = read_text().matches(['4', '7']).count();
    println!("{}", if lucky == 4 || lucky == 7 { "YES" } else { "NO" });
}
