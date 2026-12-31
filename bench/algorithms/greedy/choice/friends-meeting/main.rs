use shared::read_int;

fn main() {
    let distance = (read_int() - read_int()).abs();
    let tired = |steps: i64| steps * (steps + 1) / 2;
    println!("{}", tired(distance / 2) + tired(distance - distance / 2));
}
