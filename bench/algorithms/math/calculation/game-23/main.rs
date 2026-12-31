use shared::read_pair;

fn moves_to(from: i64, to: i64) -> Option<i64> {
    if from == to {
        return Some(0);
    }
    if from > to {
        return None;
    }

    let moves = moves_to(from * 2, to).or_else(|| moves_to(from * 3, to))?;
    Some(moves + 1)
}

fn main() {
    let (from, to) = read_pair();
    println!("{}", moves_to(from, to).unwrap_or(-1));
}
