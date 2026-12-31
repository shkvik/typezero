use shared::read_triple;

fn main() {
    let (first, second, modulo) = read_triple();
    let is_winning = |start: &i64| (modulo - start * 1_000_000_000 % modulo) % modulo > second;

    match (1..=first.min(modulo)).find(is_winning) {
        Some(start) => println!("1 {start:09}"),
        None => println!("2"),
    }
}
