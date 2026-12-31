use shared::read_triple;

fn main() {
    let (size, sum, whole) = read_triple();
    let mut answer = 0;

    for bit in 0..20 {
        let own = 1i64 << bit;

        if size % 2 == 0 || whole & own == 0 || sum < own {
            continue;
        }

        let rest = whole ^ own;
        let taken = sum - own;
        let mut is_odd = false;
        // All the parts of the other bits: the choice is odd if the bits of one number are inside the other.
        let mut part = rest;

        loop {
            is_odd ^= taken & !(size * (part | own) - own) == 0;

            if part == 0 {
                break;
            }

            part = (part - 1) & rest;
        }
        if is_odd {
            answer |= own;
        }
    }

    println!("{answer}");
}
