use shared::read_int;

fn main() {
    let base = read_int();
    let number = read_int();
    let mut value = base;
    let mut importance = 0;

    while value < number {
        value *= base;
        importance += 1;
    }
    if value == number {
        println!("YES\n{importance}");
    } else {
        println!("NO");
    }
}
