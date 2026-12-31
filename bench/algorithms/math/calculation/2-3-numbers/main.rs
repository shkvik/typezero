use shared::read_pair;

fn main() {
    let (from, to) = read_pair();
    let mut found = 0;
    let mut twos = 1;

    while twos <= to {
        let mut value = twos;

        while value <= to {
            if value >= from {
                found += 1;
            }

            value *= 3;
        }

        twos *= 2;
    }

    println!("{found}");
}
