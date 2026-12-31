use shared::read_pair;

fn main() {
    let (start, goal) = read_pair();
    let mut steps = vec![goal];
    let mut number = goal;

    while number > start {
        if number % 2 == 0 {
            number /= 2;
        } else if number % 10 == 1 {
            number /= 10;
        } else {
            break;
        }

        steps.push(number);
    }
    if number != start {
        println!("NO");

        return;
    }

    let texts: Vec<String> = steps.iter().rev().map(i64::to_string).collect();
    println!("YES\n{}\n{}", texts.len(), texts.join(" "));
}
