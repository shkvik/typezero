use shared::read_pair;

fn main() {
    let (count, place) = read_pair();
    let odd = (count + 1) / 2;
    println!("{}", if place <= odd { 2 * place - 1 } else { 2 * (place - odd) });
}
