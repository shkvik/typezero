use shared::read_int;

fn main() {
    let hobbits = read_int();
    let days = (1..).find(|days| days * (days + 1) / 2 > hobbits).unwrap() as usize;
    let mut guests: Vec<Vec<String>> = vec![Vec::new(); days];
    let mut hobbit = 1;

    for first in 0..days {
        for second in first + 1..days {
            guests[first].push(hobbit.to_string());
            guests[second].push(hobbit.to_string());
            hobbit += 1;
        }
    }

    println!("{days}");

    for list in guests {
        println!("{}", list.join(" "));
    }
}
