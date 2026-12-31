use shared::read_int;

fn main() {
    let steps = [read_int(), read_int(), read_int(), read_int()];
    let dragons = read_int();
    println!("{}", (1..=dragons).filter(|dragon| steps.iter().any(|step| dragon % step == 0)).count());
}
