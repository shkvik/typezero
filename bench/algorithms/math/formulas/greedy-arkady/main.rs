use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (candies, people, most, limit) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut best = 0;

    for times in 1..=limit.min((candies - 1) / people + 1) {
        let parts = people * (times - 1) + 1;
        let size = most.min(candies / parts);

        if size > 0 && (candies / size + people - 1) / people == times {
            best = best.max(size * times);
        }
    }

    println!("{best}");
}
