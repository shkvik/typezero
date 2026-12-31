use shared::read_triple;

fn side(count: i64, most: i64) -> i64 {
    if most > count {
        count * (2 * most - count - 1) / 2
    } else {
        most * (most - 1) / 2 + count - most + 1
    }
}

fn main() {
    let (hobbits, pillows, bed) = read_triple();
    let mut low = 1;
    let mut high = pillows + 1;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if middle + side(bed - 1, middle) + side(hobbits - bed, middle) <= pillows {
            low = middle;
        } else {
            high = middle;
        }
    }

    println!("{low}");
}
