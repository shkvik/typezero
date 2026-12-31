use shared::read_pair;

fn main() {
    let (taken, top) = read_pair();
    let is_free = |branch: &i64| {
        (2..=taken).take_while(|factor| factor * factor <= *branch).all(|factor| branch % factor != 0)
    };

    println!("{}", (taken + 1..=top).rev().find(is_free).unwrap_or(-1));
}
