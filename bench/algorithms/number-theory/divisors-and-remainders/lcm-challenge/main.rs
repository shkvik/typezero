use shared::read_int;

fn main() {
    let most = read_int();
    let answer = match most {
        1 | 2 => most,
        _ if most % 2 == 1 => most * (most - 1) * (most - 2),
        _ if most % 3 != 0 => most * (most - 1) * (most - 3),
        _ => (most - 1) * (most - 2) * (most - 3),
    };

    println!("{answer}");
}
