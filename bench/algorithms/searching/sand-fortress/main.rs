use shared::read_pair;

/// The smallest number from "low" + 1 on that fits; all the numbers after it fit too.
fn first_from(low: i64, fits: impl Fn(i64) -> bool) -> i64 {
    let mut low = low;
    let mut high = 2_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if fits(middle) {
            high = middle;
        } else {
            low = middle;
        }
    }

    high
}

fn main() {
    let (packs, fence) = read_pair();

    if fence >= 2_000_000_000 || fence * (fence + 1) / 2 >= packs {
        println!("{}", first_from(0, |middle| middle * (middle + 1) / 2 >= packs));

        return;
    }

    let wall = fence * (fence - 1) / 2;
    let low = first_from(fence, |middle| middle * middle - wall > packs) - 1;
    let rest = packs - (low * low - wall);
    println!("{}", 2 * low - fence + (rest + low - 1) / low);
}
