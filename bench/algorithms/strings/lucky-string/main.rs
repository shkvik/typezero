use shared::read_int;

fn main() {
    println!("{}", "abcd".chars().cycle().take(read_int() as usize).collect::<String>());
}
