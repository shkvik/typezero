use shared::read_int;

fn main() {
    let rank = read_int();
    let mut low = 2i64;
    let mut high = 2_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if (middle + 1) / 2 - 1 + (middle / 4 - 1).max(0) >= rank {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{high}");
}
