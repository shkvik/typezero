use shared::read_text;

fn main() {
    let stones = read_text().into_bytes();
    let mut place = 0;

    for color in read_text().bytes() {
        if stones[place] == color {
            place += 1;
        }
    }

    println!("{}", place + 1);
}
