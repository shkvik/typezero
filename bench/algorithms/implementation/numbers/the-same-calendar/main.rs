use shared::read_int;

fn is_leap(year: i64) -> bool {
    year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)
}

fn main() {
    let start = read_int();
    let mut year = start;
    let mut shift = 0;

    while year == start || shift != 0 || is_leap(year) != is_leap(start) {
        shift = (shift + if is_leap(year) { 2 } else { 1 }) % 7;
        year += 1;
    }

    println!("{year}");
}
