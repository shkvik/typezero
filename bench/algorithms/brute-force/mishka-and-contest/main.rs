use shared::{read_ints, read_pair};

fn main() {
    let (_, skill) = read_pair();
    let problems = read_ints();
    let first = problems.iter().position(|own| *own > skill);
    let last = problems.iter().rposition(|own| *own > skill);
    let solved = match (first, last) {
        (Some(first), Some(last)) => problems.len() - (last - first + 1),
        _ => problems.len(),
    };

    println!("{solved}");
}
