use shared::read_triple;

fn main() {
    let (mut now, mut next, index) = read_triple();

    for _ in 0..index {
        (now, next) = (next, now + next);
    }

    println!("{now}");
}
