use shared::read_int;

fn main() {
    let boys = read_int();
    let girls = read_int();
    let players = read_int();
    println!("{}", boys.min(players) - (players - girls).max(0) + 1);
}
