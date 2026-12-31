use shared::read_int;

fn main() {
    let squares = read_int();
    let side = (1..).find(|side| side * side > squares).unwrap() - 1;
    let extra = match squares - side * side {
        0 => 0,
        rest if rest <= side => 1,
        _ => 2,
    };

    println!("{}", 2 * side + extra);
}
