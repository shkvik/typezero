use shared::{read_int, read_text};

const MONTHS: [&str; 12] = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
];

fn main() {
    let name = read_text();
    let now = MONTHS.iter().position(|month| *month == name).unwrap();
    println!("{}", MONTHS[(now + read_int() as usize) % 12]);
}
