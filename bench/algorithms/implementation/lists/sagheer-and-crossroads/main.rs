use shared::read_ints;

fn main() {
    let lights = [read_ints(), read_ints(), read_ints(), read_ints()];
    let is_green = |part: usize, lane: usize| lights[part % 4][lane] == 1;
    let is_possible = (0..4).any(|part| {
        let has_car = (0..3).any(|lane| is_green(part, lane) || is_green(part + lane + 1, lane));
        is_green(part, 3) && has_car
    });

    println!("{}", if is_possible { "YES" } else { "NO" });
}
