use shared::read_triple;

fn main() {
    let (logs, length, least) = read_triple();
    let mut can_gnaw = false;
    let mut factor = 1;

    while factor * factor <= length {
        if length % factor == 0 {
            can_gnaw |= factor >= least && factor < length || length / factor >= least && factor > 1;
        }

        factor += 1;
    }

    println!("{}", if logs % 2 == 1 && can_gnaw { "Timur" } else { "Marsel" });
}
