use shared::read_text;

fn main() {
    let name = read_text();
    let friends = ["Danil", "Olya", "Slava", "Ann", "Nikita"];
    let found: usize = friends.iter().map(|friend| name.matches(friend).count()).sum();
    println!("{}", if found == 1 { "YES" } else { "NO" });
}
