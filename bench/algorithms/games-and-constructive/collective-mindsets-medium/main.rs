use shared::read_int;

fn main() {
    let people = read_int();
    let safe = if people % 2 == 0 { 1 << people.ilog2() } else { 1 };
    println!("{}", (people - safe) / 2);
}
