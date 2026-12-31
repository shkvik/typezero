use shared::read_int;

fn main() {
    let kids = read_int();
    let mut place = 0;
    let mut thrown = Vec::new();

    for step in 1..kids {
        place = (place + step) % kids;
        thrown.push((place + 1).to_string());
    }

    println!("{}", thrown.join(" "));
}
