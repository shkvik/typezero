use shared::read_int;

fn main() {
    let mounds = read_int();
    let place = |step: i64| if step % 2 == 0 { step / 2 + 1 } else { mounds - step / 2 };
    let route: Vec<String> = (0..mounds).map(|step| place(step).to_string()).collect();
    println!("{}", route.join(" "));
}
