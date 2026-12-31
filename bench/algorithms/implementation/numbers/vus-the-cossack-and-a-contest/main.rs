use shared::read_triple;

fn main() {
    let (people, pens, notebooks) = read_triple();
    println!("{}", if pens.min(notebooks) >= people { "Yes" } else { "No" });
}
