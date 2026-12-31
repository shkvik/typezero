use shared::read_int;

fn main() {
    let sections = read_int() as usize;
    let odd = sections % 2;
    println!("{}{}", "7".repeat(odd), "1".repeat(sections / 2 - odd));
}
