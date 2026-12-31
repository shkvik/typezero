use shared::read_int;

fn main() {
    let place = read_int() as usize;
    let mut line = String::new();
    let mut number = 1;

    while line.len() < place {
        line += &number.to_string();
        number += 1;
    }

    println!("{}", &line[place - 1..place]);
}
