use shared::read_int;

fn main() {
    let moves = read_int() % 6;
    let mut shell = read_int();

    for step in (1..=moves).rev() {
        let left = 1 - step % 2;

        if shell == left {
            shell = left + 1;
        } else if shell == left + 1 {
            shell = left;
        }
    }

    println!("{shell}");
}
