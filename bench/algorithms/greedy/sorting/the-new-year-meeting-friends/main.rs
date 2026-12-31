use shared::read_ints;

fn main() {
    let houses = read_ints();
    println!("{}", houses.iter().max().unwrap() - houses.iter().min().unwrap());
}
