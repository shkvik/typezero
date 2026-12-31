use shared::read_pair;

fn main() {
    let (steps, multiple) = read_pair();
    let moves = ((steps + 1) / 2 + multiple - 1) / multiple * multiple;
    println!("{}", if moves <= steps { moves } else { -1 });
}
