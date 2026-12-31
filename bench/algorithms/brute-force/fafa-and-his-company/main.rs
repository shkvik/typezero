use shared::read_int;

fn main() {
    let employees = read_int();
    println!("{}", (1..employees).filter(|leaders| employees % leaders == 0).count());
}
