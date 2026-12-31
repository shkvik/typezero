use shared::read_ints;

fn main() {
    let corners = read_ints();
    let wide = (corners[2] - corners[0]) / 2;
    let high = (corners[3] - corners[1]) / 2;
    println!("{}", (wide + 1) * (high + 1) + wide * high);
}
