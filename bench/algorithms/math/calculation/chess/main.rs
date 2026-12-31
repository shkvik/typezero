use shared::read_text;

type Place = (i64, i64);

fn read_place() -> Place {
    let text = read_text().into_bytes();
    ((text[0] - b'a') as i64, (text[1] - b'1') as i64)
}

fn is_near(one: Place, other: Place) -> bool {
    let wide = (one.0 - other.0).abs();
    let high = (one.1 - other.1).abs();
    wide * high == 2 || wide + high == 0
}

fn main() {
    let rook = read_place();
    let knight = read_place();
    let mut ways = 0;

    for column in 0..8 {
        for row in 0..8 {
            let place = (column, row);
            let is_beaten = column == rook.0 || row == rook.1;

            if !is_beaten && !is_near(place, rook) && !is_near(place, knight) {
                ways += 1;
            }
        }
    }

    println!("{ways}");
}
