use shared::read_pair;

fn main() {
    let (size, order) = read_pair();
    let size = size as usize;
    let mut ways = vec![1, 1];

    for length in 2..=size {
        ways.push(ways[length - 1] + ways[length - 2]);
    }

    let mut permutation: Vec<usize> = (1..=size).collect();
    let mut rest = order;
    let mut place = 0;

    while place < size {
        let still = ways[size - place - 1];

        if rest <= still {
            place += 1;
        } else {
            rest -= still;
            permutation.swap(place, place + 1);
            place += 2;
        }
    }

    let texts: Vec<String> = permutation.iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
