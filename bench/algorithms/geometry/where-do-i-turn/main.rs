use shared::read_pair;

fn main() {
    let start = read_pair();
    let turn = read_pair();
    let end = read_pair();
    let cross = (turn.0 - start.0) * (end.1 - turn.1) - (turn.1 - start.1) * (end.0 - turn.0);
    println!("{}", ["RIGHT", "TOWARDS", "LEFT"][(cross.signum() + 1) as usize]);
}
