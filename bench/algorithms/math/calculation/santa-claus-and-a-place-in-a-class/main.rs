use shared::read_triple;

fn main() {
    let (_, desks, number) = read_triple();
    let place = number - 1;
    let side = if place % 2 == 0 { "L" } else { "R" };
    println!("{} {} {}", place / (2 * desks) + 1, place % (2 * desks) / 2 + 1, side);
}
