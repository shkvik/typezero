use shared::read_triple;

fn main() {
    let (needed, speed, length) = read_triple();
    println!("{}", ((needed - speed) * length + speed - 1) / speed);
}
