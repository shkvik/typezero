use shared::read_pair;

fn main() {
    let (radius, height) = read_pair();
    let rest = height % radius;
    let top = if 4 * rest * rest >= 3 * radius * radius {
        3
    } else if 2 * rest >= radius {
        2
    } else {
        1
    };

    println!("{}", 2 * (height / radius) + top);
}
