use shared::read_pair;

fn main() {
    let (size, grains) = read_pair();

    if size <= grains {
        println!("{size}");

        return;
    }

    let mut low = 0i64;
    let mut high = 2_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if middle * (middle + 1) / 2 >= size - grains {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{}", grains + high);
}
