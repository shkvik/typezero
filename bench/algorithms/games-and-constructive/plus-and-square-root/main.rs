use shared::read_int;

fn main() {
    println!("2");

    for level in 2..=read_int() {
        println!("{}", level * (level + 1) * (level + 1) - (level - 1));
    }
}
