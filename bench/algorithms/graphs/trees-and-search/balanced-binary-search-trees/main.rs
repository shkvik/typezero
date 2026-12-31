use shared::read_int;

fn main() {
    let size = read_int();
    let (mut small, mut large) = (1, 2);

    while large < size {
        let even = if small % 2 == 0 { small } else { large };
        small += even + 1;
        large += even + 1;
    }

    println!("{}", (size == small || size == large) as i64);
}
