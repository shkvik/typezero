use shared::{read_pair, read_triple};

fn main() {
    let (days, count) = read_pair();
    let mut left = vec![0; count as usize + 1];
    let mut plan = vec![0; days as usize + 1];
    let mut exams = Vec::new();

    for number in 1..=count as usize {
        let (start, day, needed) = read_triple();
        exams.push((day, start, number));
        left[number] = needed;
        plan[day as usize] = count as usize + 1;
    }

    exams.sort();

    for today in 1..=days {
        if plan[today as usize] != 0 {
            continue;
        }

        let next =
            exams.iter().find(|(day, start, number)| *start <= today && today < *day && left[*number] > 0);
        if let Some((_, _, number)) = next {
            plan[today as usize] = *number;
            left[*number] -= 1;
        }
    }
    if left.iter().any(|needed| *needed > 0) {
        println!("-1");

        return;
    }

    let words: Vec<String> = plan[1..].iter().map(|number| number.to_string()).collect();
    println!("{}", words.join(" "));
}
