use shared::read_int;

fn main() {
    let layers: Vec<&str> =
        (0..read_int()).map(|index| if index % 2 == 0 { "I hate" } else { "I love" }).collect();
    println!("{} it", layers.join(" that "));
}
