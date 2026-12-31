use shared::read_int;

fn main() {
    let cards = read_int();
    let heights = (1..)
        .take_while(|floors| floors * (3 * floors + 1) / 2 <= cards)
        .filter(|floors| (cards + floors) % 3 == 0);
    println!("{}", heights.count());
}
