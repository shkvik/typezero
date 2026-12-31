use shared::read_int;

fn main() {
    let mut place = read_int() - 1;
    let mut digits = 1;
    let mut first = 1;

    while place >= first * 9 * digits {
        place -= first * 9 * digits;
        first *= 10;
        digits += 1;
    }

    let number = (first + place / digits).to_string();
    let index = (place % digits) as usize;
    println!("{}", &number[index..=index]);
}
