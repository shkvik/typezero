use shared::read_int;

fn main() {
    let weight = read_int();
    println!("{}", if weight % 2 == 0 && weight > 2 { "YES" } else { "NO" });
}
