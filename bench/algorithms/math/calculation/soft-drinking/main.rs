use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let drink = numbers[1] * numbers[2] / numbers[6];
    let limes = numbers[3] * numbers[4];
    let salt = numbers[5] / numbers[7];
    println!("{}", drink.min(limes).min(salt) / numbers[0]);
}
