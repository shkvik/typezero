use shared::read_int;

fn main() {
    let mut place = read_int();
    let mut row = 1;

    while place > row {
        place -= row;
        row += 1;
    }

    println!("{place}");
}
