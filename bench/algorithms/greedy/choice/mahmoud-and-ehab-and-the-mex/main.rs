use shared::{read_ints, read_pair};

fn main() {
    let (_, mex) = read_pair();
    let numbers = read_ints();
    let missing = (0..mex).filter(|number| !numbers.contains(number)).count();
    println!("{}", missing + numbers.contains(&mex) as usize);
}
