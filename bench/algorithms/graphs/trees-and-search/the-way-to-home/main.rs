use shared::{read_pair, read_text};

const FAR: i64 = 1000;

fn main() {
    let (_, jump) = read_pair();
    let mut steps = vec![0];

    for (place, lily) in read_text().bytes().enumerate().skip(1) {
        let from = place.saturating_sub(jump as usize);
        let best = steps[from..].iter().min().unwrap() + 1;
        steps.push(if lily == b'1' { best } else { FAR });
    }

    let last = steps[steps.len() - 1];
    println!("{}", if last >= FAR { -1 } else { last });
}
