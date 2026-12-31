use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (people, planes, sheet, pack) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let sheets = (planes + sheet - 1) / sheet * people;
    println!("{}", (sheets + pack - 1) / pack);
}
