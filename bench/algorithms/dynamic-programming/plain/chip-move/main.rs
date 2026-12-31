use shared::read_pair;

const MODULO: i64 = 998_244_353;

fn main() {
    let (size, first) = read_pair();
    let size = size as usize;
    let mut answer = vec![0; size + 1];
    let mut ways = vec![0; size + 1];
    let mut least = 0;
    ways[0] = 1;

    for step in first as usize.. {
        least += step;

        if least > size {
            break;
        }

        let mut next = vec![0; size + 1];

        for place in least..=size {
            next[place] = (ways[place - step] + next[place - step]) % MODULO;
            answer[place] = (answer[place] + next[place]) % MODULO;
        }

        ways = next;
    }

    let texts: Vec<String> = answer[1..].iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
